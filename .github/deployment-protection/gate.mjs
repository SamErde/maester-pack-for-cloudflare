import { createHmac, createSign, timingSafeEqual } from 'node:crypto'
import { createServer } from 'node:http'

const apiOrigin = 'https://api.github.com'
const repository = 'SamErde/maester-pack-for-cloudflare'
const repositoryId = 1477827455
const maintainerId = 20478745
const environment = 'cloudflare-live-maintainer'
const workflow = '.github/workflows/live-cloudflare-validation.yml'
const workflowId = 436412169
const shaPattern = /^[a-f0-9]{40}$/

export function canApprove({ event, run, pr, workflowBlob, trustedBranches, expectedBlob }) {
  return event.action === 'requested' &&
    event.event === 'pull_request' &&
    event.environment === environment &&
    event.repository?.id === repositoryId &&
    run.workflow_id === workflowId &&
    run.path === workflow &&
    run.event === 'pull_request' &&
    run.status === 'waiting' &&
    run.run_attempt === 1 &&
    run.repository?.id === repositoryId &&
    run.head_repository?.id === repositoryId &&
    run.actor?.id === maintainerId &&
    run.triggering_actor?.id === maintainerId &&
    pr.state === 'open' &&
    !pr.draft &&
    pr.user?.id === maintainerId &&
    pr.base?.repo?.id === repositoryId &&
    pr.base.ref === 'main' &&
    pr.head?.repo?.id === repositoryId &&
    pr.head.ref === run.head_branch &&
    trustedBranches.has(pr.head.ref) &&
    shaPattern.test(run.head_sha) &&
    pr.head.sha === run.head_sha &&
    (event.sha === run.head_sha || event.sha === pr.merge_commit_sha) &&
    shaPattern.test(expectedBlob) &&
    workflowBlob === expectedBlob
}

export function validSignature(body, signature, secret) {
  if (typeof signature !== 'string' || !/^sha256=[a-f0-9]{64}$/.test(signature)) return false
  const expected = createHmac('sha256', secret).update(body).digest()
  return timingSafeEqual(expected, Buffer.from(signature.slice(7), 'hex'))
}

function appJwt(appId, privateKey) {
  const now = Math.floor(Date.now() / 1000)
  const encode = value => Buffer.from(JSON.stringify(value)).toString('base64url')
  const body = encode({ alg: 'RS256', typ: 'JWT' }) + '.' +
    encode({ iss: appId, iat: now - 60, exp: now + 540 })
  return body + '.' + createSign('RSA-SHA256').update(body).sign(privateKey, 'base64url')
}

async function github(path, token, body) {
  const response = await fetch(apiOrigin + path, {
    method: body === undefined ? 'GET' : 'POST',
    headers: {
      Authorization: 'Bearer ' + token,
      Accept: 'application/vnd.github+json',
      'Content-Type': 'application/json',
      'X-GitHub-Api-Version': '2022-11-28'
    },
    body: body === undefined ? undefined : JSON.stringify(body),
    redirect: 'error',
    signal: AbortSignal.timeout(5000)
  })
  if (!response.ok) throw new Error('GitHub request failed')
  return response.status === 204 ? undefined : response.json()
}

export async function handleDeployment(event, config, request = github) {
  const callbacks = /^https:\/\/api\.github\.com\/repos\/SamErde\/maester-pack-for-cloudflare\/actions\/runs\/([1-9][0-9]*)\/deployment_protection_rule$/i
  const runId = callbacks.exec(event.deployment_callback_url)?.[1]
  const prNumber = /^refs\/pull\/([1-9][0-9]*)\/merge$/.exec(event.ref)?.[1]
  if (!runId || !prNumber || event.action !== 'requested' ||
      event.event !== 'pull_request' || event.environment !== environment ||
      event.repository?.id !== repositoryId || event.installation?.id !== config.installationId ||
      event.sender?.id !== maintainerId || !shaPattern.test(event.sha)) return false

  const repoPath = '/repos/' + repository
  const runPath = repoPath + '/actions/runs/' + runId
  const credentials = await request('/app/installations/' + config.installationId + '/access_tokens',
    appJwt(config.appId, config.privateKey), { repository_ids: [repositoryId] })
  const token = credentials.token
  const run = await request(runPath, token)
  if (!shaPattern.test(run.head_sha)) return false
  const file = await request(repoPath + '/contents/' + workflow + '?ref=' + run.head_sha, token)
  // Read the PR last so a new push invalidates this deployment before approval.
  const pr = await request(repoPath + '/pulls/' + prNumber, token)
  if (String(pr.number) !== prNumber || String(run.id) !== runId ||
      !canApprove({ event, run, pr, workflowBlob: file.sha, ...config })) return false

  await request(runPath + '/deployment_protection_rule', token, {
    environment_name: environment,
    state: 'approved',
    comment: 'Verified maintainer PR, trusted branch, workflow and current head.'
  })
  return true
}

export function start(config) {
  return createServer(async (request, response) => {
    if (request.method !== 'POST' || request.url !== '/github/webhook') {
      response.writeHead(404).end()
      return
    }
    try {
      const chunks = []
      let size = 0
      for await (const chunk of request) {
        size += chunk.length
        if (size > 1024 * 1024) {
          response.writeHead(413).end()
          return
        }
        chunks.push(chunk)
      }
      const body = Buffer.concat(chunks)
      if (!validSignature(body, request.headers['x-hub-signature-256'], config.webhookSecret)) {
        response.writeHead(401).end()
        return
      }
      if (request.headers['x-github-event'] === 'deployment_protection_rule') {
        await handleDeployment(JSON.parse(body), config)
      }
      response.writeHead(204).end()
    } catch {
      // Do not log request bodies, credentials, or raw API errors.
      response.writeHead(503).end()
    }
  }).listen(config.port)
}

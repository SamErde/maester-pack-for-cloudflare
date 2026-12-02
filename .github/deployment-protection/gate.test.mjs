import assert from 'node:assert/strict'
import { createHmac } from 'node:crypto'
import { test } from 'node:test'
import { canApprove, validSignature } from './gate.mjs'

const head = 'a'.repeat(40)
const blob = 'b'.repeat(40)
const repo = { id: 1477827455 }
const owner = { id: 20478745 }
const branch = 'maintainer/cloudflare'
const valid = {
  event: { action: 'requested', event: 'pull_request', environment: 'cloudflare-live-maintainer', repository: repo, sha: head },
  run: { workflow_id: 436412169, path: '.github/workflows/live-cloudflare-validation.yml',
    event: 'pull_request', status: 'waiting', run_attempt: 1, repository: repo,
    head_repository: repo, actor: owner, triggering_actor: owner, head_branch: branch, head_sha: head },
  pr: { state: 'open', draft: false, user: owner, base: { repo, ref: 'main' },
    head: { repo, ref: branch, sha: head } },
  workflowBlob: blob,
  expectedBlob: blob,
  trustedBranches: new Set([branch])
}

test('approves a matching maintainer deployment', () => assert.equal(canApprove(valid), true))
for (const [name, patch] of [
  ['different author', { pr: { ...valid.pr, user: { id: 1 } } }],
  ['fork', { pr: { ...valid.pr, head: { ...valid.pr.head, repo: { id: 1 } } } }],
  ['stale run', { run: { ...valid.run, head_sha: 'c'.repeat(40) } }],
  ['different workflow', { run: { ...valid.run, workflow_id: 1 } }],
  ['changed workflow content', { workflowBlob: 'd'.repeat(40) }],
  ['different deployment SHA', { event: { ...valid.event, sha: 'e'.repeat(40) } }],
  ['untrusted branch', { trustedBranches: new Set() }],
  ['contributor rerun', { run: { ...valid.run, triggering_actor: { id: 1 }, run_attempt: 2 } }],
  ['manual environment', { event: { ...valid.event, environment: 'cloudflare-live-validation' } }]
]) {
  test('does not approve ' + name, () => assert.equal(canApprove({ ...valid, ...patch }), false))
}

test('authenticates the unmodified raw webhook body', () => {
  const secret = 'unit-test-fixture'
  const body = Buffer.from('{"action":"requested"}')
  const signature = 'sha256=' + createHmac('sha256', secret).update(body).digest('hex')
  assert.equal(validSignature(body, signature, secret), true)
  assert.equal(validSignature(Buffer.from('{}'), signature, secret), false)
  assert.equal(validSignature(body, undefined, secret), false)
})

import { readFileSync } from 'node:fs'
import { start } from './gate.mjs'

const { GITHUB_APP_ID, GITHUB_APP_INSTALLATION_ID, GITHUB_APP_PRIVATE_KEY_FILE,
  GITHUB_WEBHOOK_SECRET, TRUSTED_HEAD_BRANCHES, APPROVED_WORKFLOW_BLOB, PORT } = process.env

const installationId = Number(GITHUB_APP_INSTALLATION_ID)
const trustedBranches = new Set(TRUSTED_HEAD_BRANCHES?.split(',').map(branch => branch.trim()).filter(Boolean))
if (!/^\d+$/.test(GITHUB_APP_ID) || !Number.isSafeInteger(installationId) || installationId < 1 ||
    !GITHUB_APP_PRIVATE_KEY_FILE || !GITHUB_WEBHOOK_SECRET || trustedBranches.size === 0 ||
    !/^[a-f0-9]{40}$/.test(APPROVED_WORKFLOW_BLOB)) {
  throw new Error('Deployment gate configuration is incomplete')
}

start({
  appId: GITHUB_APP_ID,
  installationId,
  privateKey: readFileSync(GITHUB_APP_PRIVATE_KEY_FILE, 'utf8'),
  webhookSecret: GITHUB_WEBHOOK_SECRET,
  trustedBranches,
  expectedBlob: APPROVED_WORKFLOW_BLOB,
  port: Number(PORT ?? 3000)
})

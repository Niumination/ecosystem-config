// Permanently delete files/folders from Google Drive by provider id(s),
// looping over EVERY connected Drive account in the pool (routing means the
// object may live on any account; a 'File not found' just means try the next).
// Usage: node scripts/delete-drive-files.mjs <driveFileId> [<driveFileId>...]
// Run from backend/ so dotenvx injects .env (TOKEN_ENCRYPTION_KEY needed).
// After deleting, run POST /files/sync-google so the DB matches.
import { PrismaClient } from '@prisma/client'
import { getAuthedGoogleClient } from '../dist/modules/google/google.service.js'
import { google } from 'googleapis'

const prisma = new PrismaClient()
const ids = process.argv.slice(2)
const accounts = await prisma.connectedAccount.findMany({ where: { status: 'connected' } })
const remaining = new Set(ids)
for (const acc of accounts) {
  if (remaining.size === 0) break
  const auth = await getAuthedGoogleClient(acc)
  const drive = google.drive({ version: 'v3', auth })
  for (const id of [...remaining]) {
    try { await drive.files.delete({ fileId: id }); console.log('deleted from', acc.email, ':', id); remaining.delete(id) }
    catch (e) { if (!/not found/i.test(e.message || '')) console.log('err', acc.email, id, e.message?.slice(0, 60)) }
  }
}
console.log('still remaining:', [...remaining].join(',') || '(none)')
await prisma.$disconnect()

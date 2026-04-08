#!/bin/sh
# Ensure externalContracts.ts exists in the mounted volume.
# The volume mount shadows the build-time contracts/ directory,
# and the deployer only generates deployedContracts.ts.
if [ ! -f /app/packages/nextjs/contracts/externalContracts.ts ]; then
  cp /app/packages/nextjs/contracts.bak/externalContracts.ts /app/packages/nextjs/contracts/externalContracts.ts
fi

exec "$@"

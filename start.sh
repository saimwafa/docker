#!/bin/sh
set -e
set -x

mkdir -p /app/logs

echo "Running migrations..."
npm run migration:run

echo "Running seeds..."
npm run seed:prod

echo "Starting the application..."
exec npm run start:prod
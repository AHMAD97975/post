#!/bin/bash
PATHS=("/home/web/KUWICK.SITE/public_html" "/var/www/html" "/var/www/kuwick")
DEPLOY_PATH=""
for path in ${PATHS[@]}; do
    if [ -d "$path" ]; then
        DEPLOY_PATH="$path"
        break
    fi
done
[ -z "$DEPLOY_PATH" ] && mkdir -p /var/www/kuwick && DEPLOY_PATH="/var/www/kuwick"
echo "Deploying to: $DEPLOY_PATH"
mv /root/backend.zip $DEPLOY_PATH/
mv /root/frontend.zip $DEPLOY_PATH/
cd $DEPLOY_PATH
rm -rf backend frontend
unzip -q backend.zip -d backend
unzip -q frontend.zip -d frontend
command -v node || (curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && apt-get install -y nodejs)
command -v pm2 || npm install -g pm2
cd backend
echo -e "PORT=5000\nDB_TYPE=local\nNODE_ENV=production" > .env
npm install --production
pm2 delete kuwik-backend 2>/dev/null || true
pm2 start index.js --name kuwik-backend
pm2 save
cd ../frontend
npm install
npm run build
cp -r dist/* $DEPLOY_PATH/
cd $DEPLOY_PATH
rm -f backend.zip frontend.zip
echo "Deployed to: $DEPLOY_PATH"
pm2 status

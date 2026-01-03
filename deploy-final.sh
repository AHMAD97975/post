#!/bin/bash
DEPLOY_PATH="/home/user/web/kuwick.site/public_html"
echo "Deploying to: $DEPLOY_PATH"
mv /root/backend.zip $DEPLOY_PATH/
mv /root/frontend.zip $DEPLOY_PATH/
cd $DEPLOY_PATH
rm -rf backend frontend
unzip -q backend.zip -d backend
unzip -q frontend.zip -d frontend
if ! command -v node &> /dev/null; then
    curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
    apt-get install -y nodejs
fi
if ! command -v pm2 &> /dev/null; then
    npm install -g pm2
fi
cd backend
cat > .env <<EOF
PORT=5000
DB_TYPE=local
NODE_ENV=production
EOF
npm install --production
pm2 delete kuwik-backend 2>/dev/null || true
pm2 start index.js --name kuwik-backend
pm2 save
pm2 startup
cd ../frontend
npm install
npm run build
rm -rf $DEPLOY_PATH/*.html $DEPLOY_PATH/*.js $DEPLOY_PATH/*.css $DEPLOY_PATH/assets 2>/dev/null
cp -r dist/* $DEPLOY_PATH/
cd $DEPLOY_PATH
rm -f backend.zip frontend.zip
chown -R user:www-data $DEPLOY_PATH
echo "============================================"
echo "Deployment completed successfully!"
echo "Path: $DEPLOY_PATH"
echo "Website: https://kuwick.site"
echo "Backend: http://localhost:5000"
echo "============================================"
pm2 status

#!/bin/bash

apt update 
apt install -y apache2 mysql-server php php-mysql libapache2-mod-php 
systemctl enable apache2 mysql
systemctl start apache2 mysql 

wget https://wordpress.org/latest.tar.gz
tar -xzvf latest.tar.gz

mv ./wordpress/* /var/www/html/ 

rm /var/www/html/index.html

mysql -e "CREATE DATABASE ${database_name};"

mysql -e "CREATE USER '${username_database}'@'localhost' IDENTIFIED BY '${user_password}';"

mysql -e "GRANT ALL PRIVILEGES ON ${database_name}.* TO '${username_database}'@'localhost';"

mv /var/www/html/wp-config-sample.php /var/www/html/wp-config.php

sed -i 's/database_name_here/${database_name}/g' /var/www/html/wp-config.php
sed -i 's/username_here/${username_database}/g' /var/www/html/wp-config.php
sed -i 's/password_here/${user_password}/g' /var/www/html/wp-config.php

chown -R www-data:www-data /var/www/html/
chmod -R u=rXw,go=rX /var/www/html/
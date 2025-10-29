#!/bin/bash

# Ensure the script is run with sudo
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root or use sudo."
  exit 1
fi

# Install Docker if not already installed
if ! command -v docker &> /dev/null; then
  echo "Docker not found. Installing Docker..."
  apt-get update
  apt-get install -y apt-transport-https ca-certificates curl software-properties-common
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo apt-key add -
  add-apt-repository "deb [arch=amd64] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable"
  apt-get update
  apt-get install -y docker-ce
  systemctl start docker
  systemctl enable docker
else
  echo "Docker is already installed."
fi

# Prompt for SQL Server version
echo "Select SQL Server version:"
echo "1) 2017"
echo "2) 2019"
echo "3) 2022"
read -p "Enter choice [1-3]: " version_choice

case $version_choice in
  1) SQL_VERSION="2017-latest" ;;
  2) SQL_VERSION="2019-latest" ;;
  3) SQL_VERSION="2022-latest" ;;
  *) echo "Invalid choice. Defaulting to 2019."; SQL_VERSION="2019-latest" ;;
esac

# Prompt for SA password
DEFAULT_SA_PASSWORD="YourStrong!Passw0rd"
read -p "Enter SA password (leave blank for default): " SA_PASSWORD
SA_PASSWORD=${SA_PASSWORD:-$DEFAULT_SA_PASSWORD}

# Prompt for SQL Server port
DEFAULT_SQL_PORT=1433
read -p "Enter SQL Server port (leave blank for default 1433): " SQL_PORT
SQL_PORT=${SQL_PORT:-$DEFAULT_SQL_PORT}

# Prompt for license key
read -p "Do you want to enter a license key? (y/n): " license_choice
if [[ "$license_choice" == "y" || "$license_choice" == "Y" ]]; then
  read -p "Enter your license key: " LICENSE_KEY
  ACCEPT_EULA="Y"
else
  LICENSE_KEY=""
  ACCEPT_EULA="Y"
fi

# Run SQL Server container
docker run -e "ACCEPT_EULA=$ACCEPT_EULA" \
           -e "SA_PASSWORD=$SA_PASSWORD" \
           -e "MSSQL_PID=Standard" \
           -e "MSSQL_LICENSE_KEY=$LICENSE_KEY" \
           -p $SQL_PORT:1433 \
           --name sqlserver_container \
           -d mcr.microsoft.com/mssql/server:$SQL_VERSION

echo "SQL Server container deployed with version $SQL_VERSION on port $SQL_PORT."

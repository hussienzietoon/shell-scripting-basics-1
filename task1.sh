#!/bin/bash
if [[ $EUID -ne 0 ]]; then
    echo "This script must be run as root" >&2
    exit 1
fi
read -p " How Many Users Do You Want To Add? " num_users

BEFORE=$(getent passwd | wc -l)



for ((i=1; i<=num_users; i++)); do
    read -p " Please Enter The User Name: " user_name
    if id "$user_name" &>/dev/null; then
        echo " User '$user_name' already exists." >&2
        continue
    fi

    DEFAULT_HOME="/home/$user_name"
    DEFAULT_SHELL="/bin/bash"


    read -p "Enter home directory for $user_name [default: $DEFAULT_HOME]: " HOME_DIR
    HOME_DIR=${HOME_DIR:-$DEFAULT_HOME}

    read -p "Enter shell for $user_name [default: $DEFAULT_SHELL]: " SHELL_TYPE
    SHELL_TYPE=${SHELL_TYPE:-$DEFAULT_SHELL}

    useradd -m -d "$HOME_DIR" -s "$SHELL_TYPE" "$user_name"
    
    read -s -p "Enter password for $user_name: " PASSWORD
    echo
    echo "$user_name:$PASSWORD" | chpasswd

    read -p "do you want to add these users as sudoers? (y/n) " sudo_users

    if [[ $sudo_users == "y" || $sudo_users == "Y" ]]; then
        usermod -aG sudo "$user_name"
        echo "User '$user_name' has been added to sudoers group."
    else
        echo "Failed to create user '$user_name'." >&2
    fi
done

AFTER=$(getent passwd | wc -l)
echo "Total users before: $BEFORE"
echo "Total users after:  $AFTER"















ansible-vault decrypt ansible/inventories/production/group_vars/secret_vars.yml --vault-password-file /Users/yuriy/dev/projects/rinku/config/credentials/production.key

ansible-playbook -i ansible/inventories/production/hosts ansible/site.yml --vault-password-file config/master.key

ansible-vault view ansible/inventories/production/group_vars/secret_vars.yml --vault-password-file config/credentials/production.key


ansible-vault view ansible/inventories/production/group_vars/secret_vars.yml --vault-password-file config/credentials/production.key


-------
STAGING
ansible-playbook -i ansible/inventories/staging/hosts ansible/site.yml --vault-password-file config/credentials/staging.key

ansible-playbook -i ansible/inventories/production/hosts ansible/site.yml --vault-password-file config/credentials/production.key

ansible-vault view ansible/inventories/staging/group_vars/secret_vars.yml --vault-password-file config/credentials/staging.key

ansible-vault edit ansible/inventories/staging/group_vars/secret_vars.yml --vault-password-file config/credentials/staging.key

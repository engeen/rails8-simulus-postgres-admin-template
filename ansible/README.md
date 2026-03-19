
DECRYPT
ansible-vault decrypt ansible/inventories/production/group_vars/secret_vars.yml --vault-password-file config/credentials/production.key


ENCRYPT
ansible-vault decrypt ansible/inventories/production/group_vars/secret_vars.yml --vault-password-file config/credentials/production.key


VIEW
ansible-vault view ansible/inventories/production/group_vars/secret_vars.yml --vault-password-file config/credentials/production.key

RUN
ansible-playbook -i ansible/inventories/production/hosts ansible/site.yml --vault-password-file config/credentials/production.key


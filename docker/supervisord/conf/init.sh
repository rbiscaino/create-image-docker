#!/bin/bash

# Variáveis de ambiente com valores padrão
CRON_EXPRESSION="${CRON_EXPRESSION:-* * * * *}"
CRON_COMMAND="${CRON_COMMAND:-php /var/www/artisan schedule:run}"

LOG_FILE="/var/log/cron_exec.log"

# Cria a tarefa no cron
echo "${CRON_EXPRESSION} ${CRON_COMMAND} >> ${LOG_FILE} 2>&1" > /etc/cron.d/custom-task

# Ajusta permissões e aplica a crontab
chmod 0644 /etc/cron.d/custom-task
crontab /etc/cron.d/custom-task

# Inicia cron em primeiro plano (obrigatório no Docker)
cron -f


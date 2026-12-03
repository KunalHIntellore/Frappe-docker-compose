
FROM frappe/erpnext:version-16

USER frappe

WORKDIR /home/frappe/frappe-bench
ENV PIP_NO_CACHE_DIR=1

# Download HRMS into the Docker image
RUN bench get-app hrms --branch version-16

RUN bench get-app https://github.com/intelloreerp-web/RCPL_NextGen.git --branch main
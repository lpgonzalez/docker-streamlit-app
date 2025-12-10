#
# Makefile for streamlit app deploy with Docker
# Version:	1.0 (20251120)
# Authors:	Lisardo Prieto
#

##################################################
# GLOBAL VARIABLES
##################################################

# lpgonzalez/docker_streamlit_app:1.0

image-name = docker_streamlit_app
image-version = 1.0

####################

container-slapp = docker-streamlit-app

####################



# Source to app
######################################################

app-ext-path = ${PWD}/app
app-int-path = /app



##################################################



update:
	docker pull $(image-name):$(image-version)



init:
	make clean
	make update
	make deploy



deploy:
	make clean

	docker run -d \
		--name=$(container-slapp) \
		-p 8501:8501 \
		-v /etc/timezone:/etc/timezone:ro \
		-v /etc/localtime:/etc/localtime:ro \
		-e TZ=Europe/Madrid \
		$(image-name):$(image-version)



deploy-devel:
	make clean

	docker run -d \
		--name=$(container-slapp) \
		-p 8501:8501 \
		-v /etc/timezone:/etc/timezone:ro \
		-v /etc/localtime:/etc/localtime:ro \
		-v $(app-ext-path):$(app-int-path) \
		-e TZ=Europe/Madrid \
		$(image-name):$(image-version)



deploy-devel-interactive:
	make clean

	docker run \
		--name=$(container-slapp) \
		-p 8501:8501 \
		-v /etc/timezone:/etc/timezone:ro \
		-v /etc/localtime:/etc/localtime:ro \
		-v $(app-ext-path):$(app-int-path) \
		-e TZ=Europe/Madrid \
		-it --rm \
		$(image-name):$(image-version)



stop:
	# Stop container
	@echo "Stopping existing container..."
	docker stop $(container-slapp)  || echo "$(container-slapp) container not stopped"



clean:
	make stop

	# Remove container
	@echo "Cleaning existing container..."
	docker rm $(container-slapp)	|| echo "$(container-slapp) container not removed"



##################################################



bash:
	docker exec -it $(container-slapp) bash



##################################################

# ------------------------------------------------------------------
# New targets: build/test/runtime images and run helpers
# ------------------------------------------------------------------

.PHONY: build-prod run-prod build-prod-all



# Build production/runtime image (expects a "runtime" stage in the Dockerfile)
build-prod:
	docker build --platform linux/amd64 --target runtime \
		--tag $(image-name):$(image-version) \
		--label org.opencontainers.image.title="$(image-name)" \
		--label org.opencontainers.image.version="$(image-version)" \
		--label org.opencontainers.image.description="Streamlit app - MLFBDM @ UC3M" \
		--label org.opencontainers.image.authors="Lisardo Prieto <lpgonzal@inf.uc3m.es>" \
		--label org.opencontainers.image.vendor="Lisardo Prieto" \
		--label org.opencontainers.image.licenses="The MIT License (MIT)" \
		--label org.opencontainers.image.created="$(shell date -u +'%Y-%m-%dT%H:%M:%SZ')" \
		--label org.opencontainers.image.source="https://github.com/lpgonzalez/docker-streamlit-app" \
		--label org.opencontainers.image.documentation="https://github.com/lpgonzalez/docker-streamlit-app/blob/main/README.md" \
		.
	docker tag $(image-name):$(image-version) $(image-name):latest



# Run production container (same as deploy but non-daemonized for convenience)
run-prod:
	docker run --rm \
		--name=$(container-slapp)-prod \
		-v /etc/timezone:/etc/timezone:ro \
		-v /etc/localtime:/etc/localtime:ro \
		-v $(app-ext-path):$(app-int-path) \
		-v $(backup-destination-ext-path):$(backup-destination-int-path) \
		-v $(logs-ext-path):$(logs-int-path) \
		-e TZ=Europe/Madrid \
		-e LOG_LEVEL=$(log-level) \
		-e LOG_OUTPUT=$(log-output) \
		-e BACKUP_FILE_NAME=$(backup-file-name) \
		-it $(image-name):$(image-version)



# Convenience: build production image (alias)
build-prod-all: build-prod



push-to-repo:
	docker push -a $(image-name)



save-image:
	docker save $(image-name):$(image-version) | gzip > "$(image-name) v$(image-version).tar.gz"



load-image:
	docker load -i "$(image-name) v$(image-version).tar.gz"

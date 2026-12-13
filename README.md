# Wisecow – Docker and Kubernetes Deployment

## Project Overview

This project containerizes the Wisecow application and deploys it on Kubernetes. GitHub Actions automates Docker image building and publishing to Docker Hub.

## Application

Wisecow is a Bash-based web server that displays random quotes using Fortune and Cowsay.

- Application port: 4499
- Docker image: patty454/wisecow
- Docker Hub: https://hub.docker.com/r/patty454/wisecow

## Project Structure

```text
accuknox-wisecow-assessment/
│
├── wisecow.sh
├── Dockerfile
├── deployment.yaml
├── service.yaml
├── README.md
│
├── problem-statement-2/
│   ├── system_health.sh
│   └── app_health_check.sh
│
└── .github/
    └── workflows/
        └── docker-build.yml

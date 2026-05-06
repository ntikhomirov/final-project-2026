# Spring PetClinic DevSecOps Project

Краткий репозиторий-проект по контейнеризации, локальным проверкам безопасности, моделированию угроз, безопасному CI/CD и развёртыванию в Kubernetes.

## Оглавление

- [1. О проекте](#1-о-проекте)
- [2. Инфраструктура](#2-инфраструктура)
- [3. Состав артефактов](#3-состав-артефактов)
- [4. Быстрый старт](#4-быстрый-старт)
- [5. Подробная документация](#5-подробная-документация)
- [6. Структура репозитория](#6-структура-репозитория)
- [7. Требуемые переменные и доступы](#7-требуемые-переменные-и-доступы)
- [8. Что проверять ревьюеру](#8-что-проверять-ревьюеру)

## 1. О проекте

В репозитории выполнены следующие задачи:

- контейнеризация Spring PetClinic;
- локальные security-проверки;
- моделирование угроз;
- безопасный GitLab CI/CD;
- развёртывание в Kubernetes;
- сетевая изоляция;
- runtime-защита и аудит.

Цель проекта — показать минимально полный DevSecOps-контур для Java/Spring-приложения с PostgreSQL.

## 2. Инфраструктура

Используемая инфраструктура:

- **Jumpbox** — точка входа для SSH-доступа;
- **Debian VM** — рабочая ВМ с Docker;
- **Kali VM** — ВМ для тестирования безопасности;
- **Kubernetes cluster** — контур развёртывания приложения;
- **GitLab** — `https://devsecops.gitlab.yandexcloud.net`;
- **SonarQube** — статический анализ кода;
- **Harbor** — "https://harbor.devsecops.education-services.ru".

## 3. Состав артефактов

Основные артефакты проекта:

- [`Dockerfile`](Dockerfile) — multi-stage сборка, запуск от non-root;
- [`docker-compose.yml`](docker-compose.yaml) — локальный запуск приложения с PostgreSQL;
- [`SECURITY_DESIGN.md`](SECURITY_DESIGN.md) — схема развёртывания и моделирование угроз;
- [`.gitlab-ci.yml`](.gitlab-ci.yml) — безопасный CI/CD-пайплайн;
- `k8s/` — Kubernetes-манифесты;
- `security-reports/` — отчёты локальных и runtime-проверок;
- `docs/` — подробная проектная документация.

## 4. Быстрый старт

### Локальный запуск

```bash
docker compose --env-file ../final-project/.env.example -f ../final-project/docker-compose.yaml up
```

Приложение доступно на порту `8088`.
![img-3-2.png](img/img-3-2.png)
### Запуск локальных security-проверок

Подробные команды и примеры отчётов вынесены в документацию:

- [Локальные проверки безопасности](docs/LOCAL_SECURITY_CHECKS.md)

### CI/CD

Пайплайн GitLab автоматически выполняет:

| Job | Статус | Описание |
|-----------|-----------|-----------|
| Поиск секретов | Отсутствуют | - |
| Линтинг Dockerfile | Проблемы отсутствуют | - |
|Сканирование зависимостей и образов|Проблемы отсутствуют|В ручном сканирование присутствуют, сделаны доработки в pom. При автоматическом только INFO|
|SonarQube-анализ|Есть наличие проблема в тестирование и дублирование | На плечах разработчки|
|Сборку и публикацию образа в Harbor|push-ok|Присутствуют проблемы при ручной сборке, замена образа. Отсутствие проблем в основном образе|


Подробности:

- [CI/CD и security checks](/docs/CICD.md)

### Kubernetes

Манифесты развёртывания и security-настройки находятся в:

- [Установка в Kubernetes](/docs/KUBERNETES.md)
- [Сетевые политики](/docs/NETWORK_POLICIES.md)

## 5. Подробная документация

### Основная документация

- [Контейнеризация приложения](docs/CONTAINERIZATION.md)
- [Локальные проверки безопасности](docs/LOCAL_SECURITY_CHECKS.md)
- [Моделирование угроз](SECURITY_DESIGN.md)
- [CI/CD-пайплайн](docs/CICD.md)
- [Развёртывание в Kubernetes](docs/KUBERNETES.md)
- [Сетевые политики](docs/NETWORK_POLICIES.md)
- [Runtime-защита и аудит](docs/RUNTIME_SECURITY.md)

### Отдельные артефакты

- [Dockerfile](Dockerfile)
- [docker-compose.yml](docker-compose.yml)
- [GitLab CI](.gitlab-ci.yml)
- [Kubernetes manifests](k8s/)
- [Security reports](reports/)

## 6. Структура репозитория

```text
.
├── Dockerfile
├── docker-compose.yml
├── .gitlab-ci.yml
├── SECURITY_DESIGN.md
├── README.md
├── .env.example
├── docs/
│   ├── CONTAINERIZATION.md
│   ├── LOCAL_SECURITY_CHECKS.md
│   ├── CICD.md
│   ├── KUBERNETES.md
│   ├── NETWORK_POLICIES.md
│   └── RUNTIME_SECURITY.md
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── ingress.yaml
│   ├── postgres-statefulset.yaml
│   ├── postgres-service.yaml
│   ├── networkpolicy.yaml
│   ├── falco-rules.yaml
│   ├── kyverno-policy.yaml
│   ├── zap-job.yaml
│   └── kube-bench-job.yaml
└── security-reports/
    ├── dbench.log
    ├── dockle-report.json
    ├── gitleaks-report-devops.json
    ├── gitleaks-report-project.json
    ├── gitleaks-report.json
    ├── hadolink-report-devops.json
    ├── hadolink-report-project.json
    ├── hadolint-report.txt
    ├── sonarqube-issue.json
    ├── sonarqube-issues.json
    ├── sonarqube-quality-gate.json
    ├── sonarqube-report.txt
    ├── trivy-fs-report.json
    ├── trufflehog-report-devops.json
    ├── trufflehog-report-project.json
    ├── trufflehog-report.json
    └── tryvy-report.json
```

## 7. Требуемые переменные и доступы

Для запуска пайплайна и публикации артефактов требуются переменные GitLab CI/CD:

- `SONAR_HOST_URL`
- `SONAR_TOKEN`
- `HARBOR_REGISTRY`
- `HARBOR_PROJECT`
- `HARBOR_USERNAME`
- `HARBOR_PASSWORD`
- `DOCKER_REGISTRY`
- `DOCKER_USERNAME`
- `DOCKER_PASSWORD`

Дополнительно могут использоваться переменные приложения и PostgreSQL через `.env` и Kubernetes Secrets.

## 8. Что проверять ревьюеру

Ревьюеру должны быть доступны:

- репозиторий в GitLab с ролью `Reporter` или выше;
- успешный GitLab pipeline с артефактами сканирований;
- образ приложения в Harbor;
- отчёты в `security-reports/`;
- Kubernetes-манифесты в `k8s/`;
- документ моделирования угроз в `SECURITY_DESIGN.md`.

Ключевые точки проверки:

- приложение контейнеризировано корректно;
- Docker и Kubernetes настроены с базовыми security controls;
- секреты не захардкожены;
- CI/CD падает на критичных проблемах;
- есть отчёты сканирований и runtime-проверок;
- описаны угрозы и меры защиты.

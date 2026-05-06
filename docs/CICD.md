# CI/CD: автоматизация локальных проверок безопасности

## Назначение

В проекте настроен GitLab CI/CD-пайплайн, который автоматизирует обязательные проверки безопасности и сборку контейнерного образа.  
Пайплайн разделён на два этапа:

- `tests` — параллельные security-проверки;
- `build` — сборка, проверка и подготовка артефактов.

Конфигурация пайплайна находится в файле [.gitlab-ci.yml](.gitlab-ci.yml).

---

## Структура пайплайна

В `.gitlab-ci.yml` определены этапы:

```yaml
stages:
  - tests
  - build
```

### Этап `tests`

На этапе `tests` запускаются параллельные проверки безопасности проекта:

- **Gitleaks** — поиск секретов в репозитории;
- **TruffleHog** — дополнительный поиск потенциально утекших ключей, токенов и паролей;
- **Hadolint** — линтинг `Dockerfile`;
- **Trivy** (`trivy fs`) — поиск уязвимостей в зависимостях проекта;
- **SonarQube** — статический анализ кода.

Эти job независимы друг от друга и могут выполняться параллельно.

### Этап `build`

На этапе `build` выполняются действия по работе с контейнерным образом:

- сборка Docker-образа;
- проверка образа с помощью **Dockle**;
- публикация образа в **Harbor**;
- сбор итоговых артефактов в одной директории.

---

## Реализованные проверки

### 1. Поиск секретов

Для поиска секретов используются два инструмента:

- `gitleaks`
- `trufflehog`

#### Gitleaks
Проверяет репозиторий на наличие ключей, токенов, паролей и других чувствительных данных.  
При обнаружении секретов job завершается с ошибкой за счёт параметра:

```bash
--exit-code=1
```

Результат сохраняется в файл:

```text
security-reports/gitleaks-report.json
```

#### TruffleHog
Выполняет дополнительное сканирование файловой системы проекта:

```bash
trufflehog filesystem . --exclude-paths=ignoretrufflehog --json
```

Если файл отчёта не пустой, job принудительно завершается с ошибкой:

```bash
if [ -s security-reports/trufflehog-report.json ]; then
  exit 1
fi
```

Результат сохраняется в:

```text
security-reports/trufflehog-report.json
```

---

### 2. Линтинг Dockerfile

Для проверки `Dockerfile` используется **Hadolint**.  
Он анализирует Dockerfile на соответствие best practices и выявляет типичные ошибки контейнеризации.

Результат сохраняется в:

```text
security-reports/hadolint-report.txt
```

---

### 3. Сканирование зависимостей

Для поиска уязвимостей используется **Trivy** в режиме сканирования файловой системы проекта:

```bash
trivy fs . --scanners vuln --severity HIGH,CRITICAL --format json --output security-reports/trivy-fs-report.json --exit-code 1
```

Пайплайн настроен так, что job завершается ошибкой при обнаружении уязвимостей уровней:

- `HIGH`
- `CRITICAL`

Отчёт сохраняется в:

```text
security-reports/trivy-fs-report.json
```

---

### 4. Статический анализ кода

Для статического анализа используется **SonarQube**.  
Анализ запускается через Maven:

```bash
mvn clean verify sonar:sonar
```

В SonarQube передаются параметры проекта:

- `sonar.projectKey`
- `sonar.projectName`
- `sonar.host.url`
- `sonar.token`

После выполнения анализа дополнительно выгружается JSON-отчёт по найденным issues через API SonarQube.

Формируемые файлы:

```text
security-reports/sonarqube-report.txt
security-reports/sonarqube-issues.json
```

---

## Сборка и публикация образа

### Сборка Docker-образа

На этапе `build` выполняется сборка контейнерного образа приложения.  
Имя образа формируется из переменных:

- `HARBOR_REGISTRY`
- `HARBOR_PROJECT`
- `CI_PROJECT_NAME`
- `CI_COMMIT_SHORT_SHA`

Финальное имя образа:

```text
$HARBOR_REGISTRY/$HARBOR_PROJECT/$CI_PROJECT_NAME:$CI_COMMIT_SHORT_SHA
```

### Проверка образа с помощью Dockle

После сборки образ проходит дополнительную проверку с помощью **Dockle**.  
Dockle анализирует контейнерный образ на предмет нарушений best practices и небезопасных настроек.

Проверка выполняется с параметрами:

```bash
dockle --exit-code 1 --exit-level warn --format json
```

Это означает, что job завершится ошибкой, если обнаружены проблемы уровня `warn` и выше.

Результат сохраняется в:

```text
security-reports/dockle-report.json
```

### Публикация в Harbor

После успешной сборки и прохождения необходимых проверок образ публикуется в реестр **Harbor**.

Для аутентификации используются переменные GitLab CI/CD, а не значения в коде.

---

## Работа с чувствительными данными

В пайплайне соблюдено требование не хранить чувствительные данные в репозитории.  
Все токены и пароли должны быть заданы как **GitLab CI/CD Variables**.

Используемые переменные:

- `SONAR_HOST_URL`
- `SONAR_TOKEN`
- `HARBOR_REGISTRY`
- `HARBOR_PROJECT`
- `HARBOR_USERNAME`
- `HARBOR_PASSWORD`
- `DOCKER_REGISTRY`
- `DOCKER_USERNAME`
- `DOCKER_PASSWORD`

Таким образом:

- пароли не хранятся в `.gitlab-ci.yml`;
- токены не коммитятся в репозиторий;
- доступ к внешним системам управляется через настройки GitLab CI.

---

## Условия падения пайплайна

Пайплайн настроен на остановку при критичных проблемах безопасности.

### Пайплайн завершается ошибкой в следующих случаях:

- найдены секреты в репозитории (`Gitleaks`, `TruffleHog`);
- найдены уязвимости уровня `HIGH` или `CRITICAL` (`Trivy`);
- выявлены небезопасные настройки контейнерного образа (`Dockle`);
- ошибка возникает в статическом анализе SonarQube;
- ошибка выявлена в других обязательных security job.

Для всех ключевых job указано:

```yaml
allow_failure: false
```

Это гарантирует, что проверки являются обязательными и не будут проигнорированы.

---

## Артефакты пайплайна

Все результаты сканирования сохраняются как артефакты GitLab CI.  
Отчёты складываются в общую директорию:

```text
security-reports/
```

Основные артефакты:

- [`security-reports/gitleaks-report.json`](/security-reports/gitleaks-report.json)
- [`security-reports/trufflehog-report.json`](/security-reports/trufflehog-report.json)
- [`security-reports/hadolint-report.txt`](/security-reports/hadolint-report.txt)
- [`security-reports/trivy-fs-report.json`](/security-reports/trivy-fs-report.json)
- [`security-reports/sonarqube-report.txt`](/security-reports/sonarqube-report.txt)
- [`security-reports/sonarqube-issues.json`](/security-reports/sonarqube-issues.json)
- [`security-reports/dockle-report.json`](`/security-reports/dockle-report.json`)

Для объединения результатов используется отдельный job:

```yaml
collect_reports
```

Он подтягивает артефакты из предыдущих job через `needs` и публикует общую директорию `security-reports/` как итоговый артефакт пайплайна.

---

## Вывод

Настроенный `.gitlab-ci.yml` соответствует требованиям задания по безопасному CI/CD:

- содержит этап `tests` с параллельными security-проверками;
- содержит этап `build` для сборки, проверки и публикации образа;
- использует GitLab CI Variables для хранения чувствительных данных;
- завершает пайплайн ошибкой при обнаружении секретов и критичных уязвимостей;
- сохраняет результаты проверок в виде артефактов.

Данный пайплайн обеспечивает базовую автоматизацию DevSecOps-проверок для проекта Spring PetClinic и может использоваться как основной механизм контроля качества и безопасности при изменениях в репозитории.


### Примеры скриншотов сканирования:
***GitLab CI***
![img-3-6.png](/img/img-3-6.png)

***Harbor***
![img-3-5.png](/img/img-3-5.png)

***SonarQube***
![img-3-7.png](/img/img-3-7.png)

# Решение тестового [задания](https://docs.360.yandex.ru/docs/view?url=ya-disk-public%3A%2F%2Fg5pNrc0Cnur713gb5q6c7W%2FHUL%2Fg8nuSJL1b3WIj%2BCbAIxfsMMwtYtU6r%2FVkEy6gRAX03HPYQxcN%2B1YRYcCtZw%3D%3D&name=Effective%20Mobile%20DevOps%20%D0%A2%D0%B5%D1%81%D1%82%D0%BE%D0%B2%D0%BE%D0%B5%20%D0%B7%D0%B0%D0%B4%D0%B0%D0%BD%D0%B8%D0%B5.pdf&nosw=1)

## Описание

Реализация системы мониторинга процесса (название процесса test по условиям задания. Название процесса возможно изменить в конфигурации) для Linux

### Как работает

1. Скрипт запускается при запуске системы (написан юнит в systemd). Не жесткое требование - старт сети на машине, ожидание после запуска системы - 1 минута
2. Если целевой процесс запущен - выполняется curl-запрос на мониторинговый сервер (адрес указан в конфигурации). Если мониторинговый сервер не доступен, записывается лог в /var/log/monitoring.log
3. Если целевой процесс был перезапущен или перезапущен после простоя, записывается лог в /var/log/monitoring.log
4. Таймер monitoring.timer запускает юнит monitoring.service с минутной переодичностью.

## Требования

- Linux с systemd
- Права root для установки
- Доступ к сети (для HTTPS запросов)
- Утилиты: curl, ps, pgrep, awk

## Быстрая установка

Для удобства написаны срипты install.sh и uninstall.sh

```bash
git clone <repository-url>
cd monitoring-system
chmod +x ./install.sh
sudo ./install.sh
```

### Удаление

Для удаления выполните

```bash
sudo monitoring-uninstall
```

## Расположение файлов в системе после установки

- _Main script_: <span style='background-color: #222; padding: 2px 5px; border-radius: 3px;'>/usr/local/lib/monitoring/monitoring.sh</span>
- _Uninstaller_: <span style='background-color: #222; padding: 2px 5px; border-radius: 3px;'>/usr/local/lib/monitoring/uninstall.sh</span>
- _Configuration_: <span style='background-color: #222; padding: 2px 5px; border-radius: 3px;'>/etc/monitoring/monitoring.conf</span>
- _Service unit_: <span style='background-color: #222; padding: 2px 5px; border-radius: 3px;'>/etc/systemd/system/monitoring.service</span>
- _Timer unit_: <span style='background-color: #222; padding: 2px 5px; border-radius: 3px;'>/etc/systemd/system/monitoring.timer</span>
- _Monitoring state_: <span style='background-color: #222; padding: 2px 5px; border-radius: 3px;'>/var/run/monitoring.state</span>
- _Monitoring logs file_: <span style='background-color: #222; padding: 2px 5px; border-radius: 3px;'>/var/log/monitoring.log</span>

## Конфигурационнный файл

Редактируйте, если необходимо (после установки) <span style='background-color: #222; padding: 2px 5px; border-radius: 3px;'>/etc/monitoring/monitoring.conf</span> для кастомизации

- **PROCESS_NAME**: Имя целевого процесса
- **MONITORING_URL**: URL сервиса для мониторинга
- **CURL_TIMEOUT**: Таймаут для CURL-запроса
- **LOG_FILE**: Путь к файлу с логами (не забудьте создать файл, если изменяете конфигурацию)
- **STATE_FILE**: Путь к служебному файлу (не забудьте создать файл, если изменяете конфигурацию)
- **LOG_MESSAGE**: Сообщение, которое логируется, когда целевой процесс перезапущен
- **ERROR_MESSAGE**: Сообщение, которое логируется, когда CURL-запрос завершился с ошибкой

# Небольшой ресерч

```bash
# Посмотреть максимально возможный PID
cat /proc/sys/kernel/pid_max
```

### **Алгоритм выдачи процессам PID**

- PID выдаются последовательно
- При достижении pid_max pid сбрасывается до некоторого минимального значения
- Пропускаются уже занятые PID

При этом существует не нулевая вероятность присвоения перезапущенному процессу того же PID, что был до перезапуска. Примерная оценка для max_pid=32768 (для 32-разрядных систем) и 1500 активных процессов:

<span style='background-color: #222; padding: 2px 5px; border-radius: 3px;'>
P(вероятность повтора) ≈ 1 / (32768 - 1500) ≈ 1/31268 ≈ 0.000032 (0.0032%)
</span>

Поэтому скрипт _monitoring.sh_ для определения факта перезапуска процесса использует не только сравнение PID, но и времени запуска процесса, а так же uptime процесса.

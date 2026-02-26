# DO8_AutomationTools

## Part 1. Удаленное конфигурирование узла через Ansible

- ### vagrantfile для создания менеджера, node01, node02, который не запускает никаких скриптов оболочки для установки Docker или других инструментов:![vagrantfile](image/image1.jpg)
- ### Запуск виртуальных машин:![vagrant up](image/image2.jpg)
- ### Созданные менеджер, node01, node02:![vagrant status](image/image3.jpg)
- ### Генерация SSH-ключа на manager и перенос его на ноды, а так же проверка их:![ssh-keygen](image/image4.jpg)
- ### Команды для доступа по SSH к рабочим узлам:![ssh vagrant@192.168.56.__](image/image5.jpg)
- ### Результат работы модуля ping для Ansible:![ansible -i ~/ansible/inventory.ini all -m ping](image/image6.jpg)
- ### Инвентаризационная запись:![/home/vagrant/ansible/inventory.ini](image/image7.jpg)
- ### Сценарий, который выполняет развертывает приложение микросервиса:![first_deploy.yml](image/image8.jpg)![](image/image9.jpg)
- ### Запуск сценария:![/ansible-playbook -i ~/ansible/inventory.ini ~/ansible/playbooks/first_deploy.yml](image/image10.jpg)
- ### Проверка после деплоя:![/ansible-playbook -i ~/ansible/inventory.ini ~/ansible/playbooks/first_deploy.yml](image/image11.jpg)
- ### Результаты тестов Postman:![Postman](image/image12.jpg)
- ### Три роли для развертывания приложений, сервер Apache и Postgres; первая роль назначается в файле инвентаризации первому узлу, а две другие — второму узлу:![ls -1 roles](image/image13.jpg)
- ### Проверка Apache на node02 веб-страница по адресу http://192.168.56.12/ ![](image/image13_1.jpg)
- ### Подключение к PostgreSQL на node02 с локальной машины через SSH-туннель (localhost:15432) и вывод данных таблицы:![PGPASSWORD=postgres psql -h 127.0.0.1 -p 15432 -U postgres -d demo_db -c "\conninfo" -c "SELECT * FROM demo_table;"](image/image13_2.jpg)

## Part 2. Service Discovery

- ### Запущенные четыре машины с помощью Vagrant; файлы конфигурации для consul_server и consul_client задан advertise_addr, привязанный к интерфейсу внутренней сети Vagrant (eth1), чтобы Consul объявлял адреса из private_network:![ansible -i inventory.ini all -m shell -a ip -4 addr show eth1 | sed -n "1,5p"](image/image14.jpg)![](image/image15.jpg)
- ### Проброс портов на локальную машину (api:8082, consul_server:8500):![](image/image15_1.jpg)
- ### Плейбук для запуска ролей: install_consul_server, install_consul_client, install_db и install_hotels_service:![playbook.yml](image/image16.jpg)![](image/image17.jpg)
- ### Запуск playbook:![](image/image17_1.jpg)
- ### Роль install_consul_server: на узле consul_server Consul установлен (consul version), сервис включён и запущен (enabled/active), в конфиге указан advertise_addr=192.168.56.10, порт 8500 слушается:![install_consul_server](image/image18.jpg)
- ### Consul: участники кластера и каталог сервисов:![](image/image18_1.jpg)
- ### Consul UI: зарегистрированные сервисы (consul, hotels-service, postgres):![http://127.0.0.1:8500/ui](image/image18_2.jpg)
- ### Роль install_consul_client: на узле db Consul и Envoy установлены, агент Consul активен, в /etc/consul.d/consul.hcl задан advertise_addr=192.168.56.12, retry_join="192.168.56.10" и включён connect; sidecar consul-envoy@postgres активен (порты 19000/21000):![install_consul_client](image/image19.jpg)
- ### Роль install_db: на узле db PostgreSQL активен, а запрос к pg_database подтверждает создание БД hotels_db:![iinstall_db](image/image20.jpg)
- ### Роль install_hotels_service: на узле api устанавливаются openjdk-21-jdk и maven (как в задании), копируется исходный код сервиса в /opt/hotel-service, задаются переменные POSTGRES_* в /etc/environment, собирается JAR и сервис hotels-service запускается через systemd (active), слушает 8082; healthcheck /actuator/health возвращает HTTP 200. А так же запускает собранный jar-файл командой: java -jar /opt/hotel-service/hotel-service.jar:![install_hotels_service](image/image21.jpg)![](image/image21_1.jpg)
- ### Проверка hotels-service на api: systemd active + /actuator/health -> 200:![](image/image21_2.jpg)
- ### CRUD-тесты: ручные запросы к API hotels: POST (создание), GET (список/по id), PUT (обновление), DELETE (удаление) и проверка после удаления (404):![curl -sS http://127.0.0.1:8082/api/hotels | python3 -m json.tool](image/image22.jpg)![](image/image23.jpg)
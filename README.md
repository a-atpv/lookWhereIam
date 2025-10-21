# Where I Am App

iOS приложение для отслеживания местоположения, построенное на SwiftUI с архитектурой MVVM.

## Архитектура

### MVVM (Model-View-ViewModel)
- **Model**: Модели данных (`User`, `UserLocation`, `BaseModel`)
- **View**: SwiftUI представления (`LoginView`, `HomeView`, `LocationView`, `ProfileView`)
- **ViewModel**: Бизнес-логика (`AuthViewModel`, `UserViewModel`, `LocationViewModel`)

### Структура проекта

```
WhereIAmApp/
├── Models/                 # Модели данных
│   ├── BaseModel.swift    # Базовые протоколы и модели
│   └── User.swift         # Модели пользователя и локации
├── ViewModels/            # ViewModels
│   ├── BaseViewModel.swift
│   ├── AuthViewModel.swift
│   ├── UserViewModel.swift
│   └── LocationViewModel.swift
├── Views/                 # SwiftUI представления
│   ├── LoginView.swift
│   ├── MainTabView.swift
│   ├── HomeView.swift
│   ├── LocationView.swift
│   └── ProfileView.swift
├── Network/               # Сетевой слой
│   ├── NetworkManager.swift
│   ├── APIEndpoint.swift
│   ├── NetworkError.swift
│   └── AuthManager.swift
├── Services/              # Сервисы
│   ├── UserService.swift
│   └── LocationService.swift
└── Extensions/            # Расширения
    └── View+Extensions.swift
```

## Основные компоненты

### Network Layer
- **NetworkManager**: Базовый менеджер для HTTP запросов с Alamofire
- **APIEndpoint**: Протокол для определения API endpoints
- **AuthManager**: Управление авторизацией и токенами
- **NetworkError**: Обработка сетевых ошибок

### Services
- **UserService**: Работа с пользовательскими данными
- **LocationService**: Работа с данными о местоположении

### ViewModels
- **AuthViewModel**: Управление авторизацией
- **UserViewModel**: Управление данными пользователя
- **LocationViewModel**: Управление данными о местоположении

## Зависимости

- **Alamofire 5.10.2**: HTTP networking
- **SwiftUI**: UI framework
- **Combine**: Reactive programming
- **CoreLocation**: Location services

## Функциональность

### Аутентификация
- Регистрация пользователей
- Вход в систему
- Управление токенами доступа
- Автоматическое обновление токенов

### Отслеживание местоположения
- Получение текущего местоположения
- Отправка данных о местоположении на сервер
- Просмотр истории местоположений
- Карта с отображением текущего местоположения

### Профиль пользователя
- Просмотр информации о пользователе
- Редактирование профиля
- Удаление аккаунта

## Использование

1. Запустите приложение
2. Зарегистрируйтесь или войдите в систему
3. Разрешите доступ к местоположению
4. Просматривайте и управляйте своими данными

## Требования

- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

## Настройка

1. Откройте проект в Xcode
2. Убедитесь, что Alamofire добавлен через Swift Package Manager
3. Настройте базовый URL API в `NetworkManager.swift`
4. Соберите и запустите приложение

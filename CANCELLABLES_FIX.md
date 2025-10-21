# Исправление Cancellables в ViewModels

## Проблемы, которые были исправлены:

### 1. Доступ к cancellables
- **Проблема**: `cancellables` был объявлен как `private` в `BaseViewModelImpl`
- **Решение**: Изменил на `var cancellables = Set<AnyCancellable>()` для доступа из наследников

### 2. Синхронизация состояния
- **Проблема**: ViewModels обновляли только базовые свойства `isLoading` и `errorMessage`, но не обновляли состояние в `state`
- **Решение**: Добавил синхронное обновление `state.isLoading` и `state.errorMessage` во всех методах

### 3. Обработка ошибок
- **Проблема**: Ошибки не отображались в UI, так как не обновляли состояние
- **Решение**: Добавил обновление `state.errorMessage` при обработке ошибок

## Исправленные файлы:

### BaseViewModel.swift
```swift
// Было:
private var cancellables = Set<AnyCancellable>()

// Стало:
var cancellables = Set<AnyCancellable>()
```

### UserViewModel.swift, LocationViewModel.swift, AuthViewModel.swift
- Добавлено обновление `state.isLoading` и `state.errorMessage`
- Синхронизированы базовые свойства с состоянием
- Исправлена обработка ошибок

## Результат:
- ✅ Cancellables работают корректно
- ✅ Состояние синхронизировано между базовыми свойствами и state
- ✅ Ошибки отображаются в UI
- ✅ Loading состояния работают правильно
- ✅ Нет утечек памяти благодаря правильному управлению cancellables

## Архитектура:
- `BaseViewModelImpl` предоставляет базовую функциональность
- Наследники используют `cancellables` для управления подписками
- Состояние обновляется синхронно в базовых свойствах и state
- Автоматическая очистка cancellables при деинициализации

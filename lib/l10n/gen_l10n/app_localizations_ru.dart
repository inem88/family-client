// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get serverPageWelcomeFirstLine => 'Добро пожаловать в';

  @override
  String get serverPageWelcomeSecondLine => 'VoceChat.';

  @override
  String get serverPageHostServer => 'URL сервера';

  @override
  String get serverPageHistory => 'История';

  @override
  String get permissionsOnboardingTitle => 'Разрешения приложения';

  @override
  String get permissionsOnboardingSubtitle =>
      'Для отправки сообщений, медиа и уведомлений VoceChat запрашивает доступ ниже. Вы всегда можете изменить это в настройках системы.';

  @override
  String get permissionsOnboardingCameraTitle => 'Камера';

  @override
  String get permissionsOnboardingCameraBody =>
      'Съёмка фото и видео для чатов и сканирование QR-кодов для входа и приглашений.';

  @override
  String get permissionsOnboardingMicTitle => 'Микрофон';

  @override
  String get permissionsOnboardingMicBody =>
      'Голосовые сообщения и звук при записи видео.';

  @override
  String get permissionsOnboardingPhotosTitle => 'Фото и медиатека';

  @override
  String get permissionsOnboardingPhotosBody =>
      'Выбор изображений, видео и файлов из галереи для отправки в чатах.';

  @override
  String get permissionsOnboardingNotificationsTitle => 'Уведомления';

  @override
  String get permissionsOnboardingNotificationsBody =>
      'Показ новых сообщений и упоминаний, когда приложение в фоне.';

  @override
  String get permissionsOnboardingGrantButton => 'Разрешить и продолжить';

  @override
  String get permissionsOnboardingSkipButton => 'Продолжить без разрешений';

  @override
  String get registerNamingPageWhatsYourName => 'Как вас зовут';

  @override
  String get registerNamingPageWhatsYourNameContent =>
      'Введите имя, чтобы другие знали, как к вам обращаться. Ваше имя будет видно только участникам пространств, в которые вы вошли.';

  @override
  String get registerNamingPageInvalidNameFormat => 'Неверный формат имени';

  @override
  String get registerNamingPageSignUpFailed => 'Регистрация не удалась';

  @override
  String get registerNamingPageSignUpFailedContent =>
      'Произошла ошибка. Попробуйте позже или свяжитесь с владельцем сервера.';

  @override
  String get chatServerHelperServerConnectionError =>
      'Ошибка подключения к серверу';

  @override
  String get chatServerHelperServerConnectionErrorContent =>
      'VoceChat не может получить информацию о сервере. Проверьте формат URL (http/https), порт, или обратитесь к владельцу сервера.';

  @override
  String get chatServerHelperServerNotInitialized =>
      'Сервер не инициализирован';

  @override
  String get chatServerHelperServerNotInitializedContent =>
      'Используйте веб-клиент для инициализации.';

  @override
  String get inputInvitationLinkPageInput => 'Ввод';

  @override
  String get inputInvitationLinkPageInvitationLink => 'Ссылка-приглашение';

  @override
  String get invalidInvitationLinkWarning =>
      'Недействительная ссылка-приглашение';

  @override
  String get invalidInvitationLinkWarningContent =>
      'Обратитесь к администратору сервера за новой ссылкой или помощью.';

  @override
  String get loginPageTitle => 'Войти на';

  @override
  String get loginPageEmail => 'Эл. почта';

  @override
  String get loginPageLogin => 'Войти';

  @override
  String get loginPageLoggingin => 'Вход...';

  @override
  String get loginPageNoAccount => 'Нет аккаунта?';

  @override
  String get loginPageSignUp => 'Регистрация';

  @override
  String get loginPageOnlyInvitedDes =>
      'На этом сервере могут зарегистрироваться только приглашенные пользователи. Обратитесь к администратору за ссылкой.';

  @override
  String get passwordRegisterPageInvalidEmailFormat =>
      'Неверный формат эл. почты';

  @override
  String get passwordRegisterPageInvalidPasswordFormat =>
      'Неверный формат пароля';

  @override
  String get passwordRegisterPagePasswordNotMatch => 'Пароли не совпадают';

  @override
  String get passwordRegisterPageEmailAlreadyExists =>
      'Эл. почта уже существует';

  @override
  String get passwordRegisterPageEmailAlreadyExistsContent =>
      'Этот адрес уже зарегистрирован. Перейдите на страницу входа.';

  @override
  String get chatsDrawerServerAndAccount => 'Сервер и аккаунт';

  @override
  String get chatsDrawerServerAndAccountPl => 'Серверы и аккаунты';

  @override
  String get chatsDrawerAddNewAccount => 'Добавить аккаунт';

  @override
  String get chatsPageSearchHint => 'Поиск сообщений и пользователей';

  @override
  String get contactsPageSearchHint => 'Поиск пользователей';

  @override
  String get tabChats => 'Чаты';

  @override
  String get tabContacts => 'Контакты';

  @override
  String get tabSettings => 'Настройки';

  @override
  String get titleContacts => 'Контакты';

  @override
  String get contactDetailPageRemove => 'Удалить с сервера';

  @override
  String get chatTextFieldHint => 'Сообщение';

  @override
  String get chatMessageSearchHint => 'Поиск сообщений';

  @override
  String get chatMessageSearchEmpty => 'Сообщений не найдено';

  @override
  String get chatMessageSearchJumpFailed =>
      'Не удалось открыть сообщение. Загрузите историю ещё раз.';

  @override
  String get chatJumpToLatest => 'К последним сообщениям';

  @override
  String get settingsPageTitle => 'Настройки';

  @override
  String get settingsPageEdit => 'Изменить';

  @override
  String get settingsPageServer => 'Сервер';

  @override
  String get settingsPageServerOverview => 'Обзор';

  @override
  String get settingsPageServerFooter =>
      'Для настроек участников используйте веб-клиент.';

  @override
  String get settingsPageConfig => 'Конфигурация';

  @override
  String get settingsPageConfigFirebase => 'Firebase';

  @override
  String get settingsPageConfigFooter =>
      'Для настройки SMTP, методов входа и сторонних приложений используйте веб-клиент.';

  @override
  String get settingsPageAppBehavior => 'Общие';

  @override
  String get settingsPageChatVideoAutoplay => 'Автовоспроизведение';

  @override
  String get settingsPageChatVideoAutoplayFooter =>
      'Превью в чате, пока сообщение на экране. Выключено — только картинка, пока не откроете видео.';

  @override
  String get settingsPageBackgroundUpdateCheck => 'Проверка обновлений';

  @override
  String get settingsPageBackgroundUpdateCheckFooter =>
      'Ищет новые версии в фоне. Вручную — в разделе «О приложении».';

  @override
  String get settingsPageClearData => 'Очистить локальные данные';

  @override
  String get addContact => 'Добавить контакт';

  @override
  String get addContacts => 'Добавить контакты';

  @override
  String get archive => 'Архив';

  @override
  String get archiveBubbleAnd => 'и';

  @override
  String get archiveBubbleMore => 'ещё...';

  @override
  String get audioMessage => 'Аудиосообщение';

  @override
  String get autoDeleteMessage => 'Автоудаление сообщений';

  @override
  String get autoDeleteMessageTitle =>
      'Удалять отправленные мной сообщения в этом чате через выбранный период.';

  @override
  String get autoDeleteMessageDes =>
      'Сообщения будут удалены и на сервере, и на клиенте.';

  @override
  String get avatar => 'Аватар';

  @override
  String get birthday => 'Дата рождения';

  @override
  String get block => 'Заблокировать';

  @override
  String get blockWarning =>
      'Пользователь будет удален из контактов, и вы не сможете переписываться. Все сообщения и данные сохранятся.';

  @override
  String get call => 'Звонок';

  @override
  String get cancel => 'Отмена';

  @override
  String get changePassword => 'Сменить пароль';

  @override
  String get changePasswordFail =>
      'Не удалось сменить пароль. Проверьте старый пароль и сеть.';

  @override
  String get channel => 'Канал';

  @override
  String get clearLocalData => 'Очистить локальные данные';

  @override
  String get clearLocalDataContent =>
      'VoceChat будет закрыт. Все ваши локальные данные будут удалены.';

  @override
  String get continueStr => 'Продолжить';

  @override
  String get copy => 'Копировать';

  @override
  String get copyUrl => 'Копировать URL';

  @override
  String get day => 'день';

  @override
  String get days => 'дней';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountWarning => 'Вы уверены, что хотите удалить аккаунт?';

  @override
  String get deleteAccountWarningContent =>
      'Все ваши локальные данные будут удалены. Информация об аккаунте удалится на сервере, но сообщения останутся видимыми другим пользователям. Это действие необратимо.';

  @override
  String get deleteAccountFailWarning => 'Не удалось удалить аккаунт';

  @override
  String get deleteAccountFailWarningContent =>
      'Попробуйте позже или обратитесь к администратору.';

  @override
  String get deleteChannel => 'Удалить канал';

  @override
  String get deleteChannelWarningDes =>
      'Этот канал будет удалён. Участники потеряют доступ к его данным.';

  @override
  String get description => 'Описание';

  @override
  String get done => 'Готово';

  @override
  String get download => 'Скачать';

  @override
  String get edit => 'Изменить';

  @override
  String get edited => 'изменено';

  @override
  String get email => 'Эл. почта';

  @override
  String get emailConflictError =>
      'Этот email уже используется другим аккаунтом.';

  @override
  String get error => 'Ошибка';

  @override
  String get female => 'Женский';

  @override
  String get fetchingServerInfo => 'Получение информации о сервере';

  @override
  String get fetchingServerInfoError =>
      'Не удалось получить информацию о сервере. Проверьте URL сервера и сеть.';

  @override
  String get file => 'Файл';

  @override
  String get fileUploadError => 'Ошибка загрузки файла';

  @override
  String get fileSizeTooLargeDes => 'Размер файла превышает лимит сервера.';

  @override
  String get forward => 'Переслать';

  @override
  String get forwardAsImage => 'Переслать как изображение';

  @override
  String get forwardAsArchive => 'Переслать как архив';

  @override
  String get forwarded => 'переслано';

  @override
  String get forwardTo => 'Переслать в';

  @override
  String get gender => 'Пол';

  @override
  String get goToSettings => 'Перейти в настройки';

  @override
  String get hide => 'Скрыть';

  @override
  String get holdAndSpeak => 'Удерживайте, чтобы говорить';

  @override
  String get hour => 'час';

  @override
  String get hours => 'часов';

  @override
  String get idNumber => 'ID';

  @override
  String get image => 'Картинка';

  @override
  String get chatAttachPictureOrFile => 'Картинка / Файл';

  @override
  String get photo => 'Фото';

  @override
  String get imageBeDeletedDes => 'Возможно, изображение было удалено.';

  @override
  String get inputInvitationLink => 'Ввести ссылку-приглашение';

  @override
  String get invalidLinkFormat => 'Неверный формат ссылки';

  @override
  String get invalidLinkFormatContent =>
      'Проверьте формат ссылки или обратитесь к владельцу сервера.';

  @override
  String get invalidServerLink => 'Недействительная ссылка сервера';

  @override
  String get invalidServerLinkContent =>
      'Проверьте ссылку сервера или обратитесь к владельцу сервера.';

  @override
  String get invitationLink => 'Ссылка-приглашение';

  @override
  String get invitationLinkError => 'Ошибка ссылки-приглашения';

  @override
  String get invitationLinkGenerationError =>
      'Произошла ошибка при создании ссылки-приглашения.\nПроверьте сеть или обратитесь к владельцу сервера.';

  @override
  String get invitationLinkUrlNotMatch =>
      'В приложении задан адрес сервера по умолчанию. Ссылки-приглашения с других серверов не принимаются.';

  @override
  String get inviteNewUsers => 'Пригласить новых пользователей';

  @override
  String get language => 'Язык';

  @override
  String get logIn => 'Войти';

  @override
  String get logInTo => 'Вход на';

  @override
  String get logOut => 'Выйти';

  @override
  String get logoutWarning => 'Вы уверены, что хотите выйти';

  @override
  String get logoutWarningWithQM => 'Вы уверены, что хотите выйти?';

  @override
  String get male => 'Мужской';

  @override
  String get markdown => 'Markdown';

  @override
  String get message => 'Сообщение';

  @override
  String get messageClearTitle => 'Очистить сообщения';

  @override
  String get messageClearDes =>
      'Администратор очистил все сообщения на сервере. Локальные сообщения также будут очищены.';

  @override
  String get messageWQuantifier => 'Сообщение';

  @override
  String get messagesWQuantifier => 'Сообщения';

  @override
  String get messageDetail => 'Детали сообщения';

  @override
  String get messageDeletionFailed => 'Не удалось удалить сообщение';

  @override
  String get messageHasBeenDeleted => 'Это сообщение удалено.';

  @override
  String get members => 'Участники';

  @override
  String get microphonePermissionRequired => 'Требуется доступ к микрофону';

  @override
  String get microphonePermissionRequiredDes =>
      'Для записи голосовых сообщений нужен доступ к микрофону. Разрешите доступ в настройках.';

  @override
  String get minute => 'минута';

  @override
  String get minutes => 'минут';

  @override
  String get mute => 'Отключить звук';

  @override
  String get muteNotification => 'Отключить уведомления';

  @override
  String get name => 'Имя';

  @override
  String get networkError => 'Ошибка сети';

  @override
  String get networkErrorDes => 'Проверьте настройки сети.';

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get newPrivateChannel => 'Новый приватный канал';

  @override
  String get newPublicChannel => 'Новый публичный канал';

  @override
  String get next => 'Далее';

  @override
  String get nickname => 'Никнейм';

  @override
  String get noContent => 'Нет содержимого';

  @override
  String get noQrCodeDetected =>
      'QR-код не найден. Проверьте исходное изображение или преобразуйте его в формат .jpg.';

  @override
  String get notificationLanguage => 'Язык уведомлений';

  @override
  String get other => 'Другое';

  @override
  String get off => 'Выкл';

  @override
  String get ok => 'ОК';

  @override
  String get oldPassword => 'Старый пароль';

  @override
  String get open => 'Открыть';

  @override
  String get openWithOtherApps => 'Открыть в другом приложении';

  @override
  String get onlyAndAdminCanSendMessage =>
      'Только владелец и администратор могут отправлять сообщения';

  @override
  String get paste => 'Вставить';

  @override
  String get password => 'Пароль';

  @override
  String get confirmPassword => 'Подтвердите пароль';

  @override
  String get permissionRequired => 'Требуется разрешение';

  @override
  String get permissionRequiredDes =>
      'Перейдите в настройки и выдайте разрешение.';

  @override
  String get pin => 'Закрепить';

  @override
  String get pinChat => 'Закрепить чат';

  @override
  String get privateChannelToPublicTitle => 'Сделать канал публичным';

  @override
  String get privateChannelToPublicContent =>
      'Все участники сервера будут приглашены в этот канал. Если вы не администратор, вы потеряете владение каналом.';

  @override
  String get publicChannel => 'Публичный канал';

  @override
  String get publicChannelToPrivateTitle => 'Сделать канал приватным';

  @override
  String get publicChannelToPrivateContent =>
      'Канал не будет виден новым участникам сервера. Текущих участников это не затронет.';

  @override
  String get qrCode => 'QR-код';

  @override
  String get registrationSuccess => 'Регистрация прошла успешно';

  @override
  String get registerEmailSentDes =>
      'Письмо для регистрации отправлено. Проверьте входящие.';

  @override
  String get registrationFailed => 'Ошибка регистрации';

  @override
  String get registrationFailedDes =>
      'Во время регистрации произошла ошибка. Попробуйте позже или обратитесь к администраторам сервера.';

  @override
  String get releaseToCancel => 'Отпустите, чтобы отменить';

  @override
  String get releaseToSend => 'Отпустите, чтобы отправить';

  @override
  String get rememberMe => 'Запомнить меня';

  @override
  String get removeContact => 'Удалить контакт';

  @override
  String get removeContactWarning =>
      'Контакт будет удалён из списка, но переписка останется доступной. Все сообщения и данные сохранятся.';

  @override
  String get removeFromServer => 'Удалить с сервера';

  @override
  String get removeFromServerWarning => 'Пользователь будет удалён с сервера.';

  @override
  String get reply => 'Ответить';

  @override
  String get repliedMessageDeleted =>
      'Сообщение, на которое был ответ, удалено.';

  @override
  String get replyingTo => 'Ответ пользователю';

  @override
  String get retry => 'Повторить';

  @override
  String get resend => 'Отправить повторно';

  @override
  String get resendNotSupported =>
      'Повторная отправка этого типа сообщения не поддерживается.';

  @override
  String get resetFcmToken => 'Сбросить push-уведомления';

  @override
  String get resetFcmTokenFooter =>
      'Можно заново зарегистрировать токен Firebase для push-уведомлений, если во время входа была ошибка. Проверьте сеть — требуется доступ к сервисам Google.';

  @override
  String get save => 'Сохранить';

  @override
  String get savedItems => 'Сохранённые';

  @override
  String get saveToDownloads => 'Сохранить в папку Загрузки';

  @override
  String get saveToAlbum => 'Сохранить в альбом';

  @override
  String get savedSuccessfully => 'Файл успешно сохранён';

  @override
  String get saveFailed => 'Не удалось сохранить файл';

  @override
  String get saving => 'Сохранение...';

  @override
  String get scanQrCode => 'Сканировать QR-код';

  @override
  String get scanQrCodeToRegister => 'Сканируйте этот QR-код для регистрации';

  @override
  String get searching => 'Поиск';

  @override
  String get second => 'секунда';

  @override
  String get seconds => 'секунд';

  @override
  String get select => 'Выбрать';

  @override
  String get setNewAvatar => 'Установить новый аватар';

  @override
  String get send => 'Отправить';

  @override
  String get sendMessage => 'Отправить сообщение';

  @override
  String get share => 'Поделиться';

  @override
  String get shareInvitationLink => 'Поделиться ссылкой-приглашением';

  @override
  String get shareQrCode => 'Поделиться QR-кодом';

  @override
  String get showInFileSystem => 'Файл можно открыть в файловом менеджере.';

  @override
  String get signIn => 'Войти';

  @override
  String get signUp => 'Регистрация';

  @override
  String get signUpTo => 'Зарегистрироваться на';

  @override
  String get tick => '✓';

  @override
  String get switchServer => 'Сменить сервер';

  @override
  String get tapForMore => 'Нажмите, чтобы увидеть больше';

  @override
  String get text => 'Текст';

  @override
  String get to => 'в';

  @override
  String get today => 'Сегодня';

  @override
  String get transferOwnership => 'Передать права владельца';

  @override
  String get unblock => 'Разблокировать';

  @override
  String get unmute => 'Включить звук';

  @override
  String get unpin => 'Открепить';

  @override
  String get unsupportedMessageType => 'Неподдерживаемый тип сообщения';

  @override
  String get uploadError => 'Ошибка загрузки';

  @override
  String get uploadErrorContent => 'Размер аватара превышает лимит.';

  @override
  String get userBlocked => 'Вы заблокировали этого пользователя.';

  @override
  String get userEmail => 'Email пользователя';

  @override
  String get userId => 'ID пользователя';

  @override
  String get userInfo => 'Информация о пользователе';

  @override
  String get userName => 'Имя пользователя';

  @override
  String get userNotContact => 'Этот пользователь не в вашем списке контактов.';

  @override
  String get userSearchNoResult =>
      'Пользователь не существует или недоступен для поиска.';

  @override
  String get userSettings => 'Настройки пользователя';

  @override
  String get version => 'Версия';

  @override
  String get video => 'Видео';

  @override
  String get viewChatHistory => 'Показать историю чата';

  @override
  String get voice => 'Голос';

  @override
  String get week => 'неделя';

  @override
  String get weeks => 'недель';

  @override
  String get yesterday => 'Вчера';

  @override
  String get you => 'Вы';

  @override
  String get leave => 'Покинуть';

  @override
  String get leaveChannel => 'Покинуть канал';

  @override
  String get leaveChannelWarningDes =>
      'Этот канал и его сообщения будут удалены со всех ваших устройств.';

  @override
  String get leaveChannelTransferOwnerDes =>
      'Как владелец, перед выходом вы должны передать права владения.';

  @override
  String get chatsBarNewChannel => 'Новый канал';

  @override
  String get chatsBarNewDm => 'Новый личный чат';

  @override
  String get newChannelPageTitle => 'Создать канал';

  @override
  String get newChannelPageName => 'Название канала';

  @override
  String get newChannelPageDes => 'Описание';

  @override
  String get newChannelPagePrivateChannel => 'Приватный канал';

  @override
  String get newChannelPagePrivateEnableDes =>
      'Только выбранные участники смогут видеть этот канал.';

  @override
  String get newChannelPagePrivateDisableDes =>
      'Все участники сервера смогут видеть этот канал.';

  @override
  String get newChannelPagePrivateDes =>
      'Только администраторы могут создавать публичные каналы.';

  @override
  String get newPrivateChannelSelectTitle => 'Создать приватный канал';

  @override
  String get newDmPageTitle => 'Новый личный чат';

  @override
  String get serverInfoSettingTitle => 'Обзор сервера';

  @override
  String get serverInfoSettingNameHint => 'Название сервера';

  @override
  String get serverInfoSettingDesHint => 'Описание сервера';

  @override
  String get serverInfoSettingFooter =>
      'Изменения будут видны после перезапуска приложения или повторного входа.';

  @override
  String get aboutPageTitle => 'О VoceChat';

  @override
  String get aboutPageCheckUpdates => 'Проверить обновления';

  @override
  String get aboutPageChangeLog => 'список изменений';

  @override
  String get aboutPageUpdateTitleUpToDate => 'Установлена актуальная версия';

  @override
  String get aboutPageUpdateTitleUpToDateContent =>
      'Вы используете последнюю версию приложения VoceChat.';

  @override
  String get aboutPageSideloadUpdateTitle => 'Доступно обновление';

  @override
  String aboutPageSideloadUpdateContent(String version) {
    return 'Доступна версия $version. Скачайте APK для установки.';
  }

  @override
  String get aboutPageSideloadInstallPermissionHint =>
      'Для установки скачанного APK Android запрашивает разрешение устанавливать приложения из этого источника. После загрузки система покажет запрос; если вы отказывали раньше — включите в Настройки → Приложения → VoceChat → Установка неизвестных приложений (название может отличаться).';

  @override
  String get aboutPageApkDownloading => 'Загрузка обновления…';

  @override
  String aboutPageApkDownloadProgress(int percent) {
    return 'Загрузка обновления… $percent%';
  }

  @override
  String get aboutPageApkDownloadFailed => 'Не удалось скачать обновление.';

  @override
  String get aboutPageApkInstallBlocked =>
      'Разрешите установку приложений из этого источника в настройках системы и повторите попытку.';

  @override
  String get aboutPageApkOpenBrowserFallback => 'Открываю загрузку в браузере.';

  @override
  String aboutPageBackgroundUpdateSnack(String version) {
    return 'Доступно обновление $version.';
  }

  @override
  String get aboutPageBackgroundUpdateAction => 'Установить';

  @override
  String get aboutPageCopyRight => '© Privoce Inc. Все права защищены.';

  @override
  String get firebaseEnable => 'Включить';

  @override
  String get savedItemEmptyChatDes => 'В этом чате нет сохранённых элементов.';

  @override
  String get savedItemEmptyChannelDes =>
      'В этом канале нет сохранённых элементов.';

  @override
  String get pinnedMsgPageEmptyChannelDes =>
      'В этом канале нет закреплённых сообщений.';

  @override
  String get pinnedMsgPageUnPinTitle => 'Открепить сообщение';

  @override
  String get pinnedMsgPageUnPinContent =>
      'Вы уверены, что хотите открепить это сообщение?';

  @override
  String get pinnedMsgPageUnPinErrorTitle => 'Ошибка открепления сообщения';

  @override
  String get pinnedMsgPageUnPinErrorContent =>
      'Произошла ошибка при откреплении сообщения.';

  @override
  String get memberAddPageTitle => 'Добавить участников';

  @override
  String get memberAddPageAdd => 'Добавить';

  @override
  String get memberAddPageAddMembers => 'Добавить участников';

  @override
  String get memberAddPageInvitationLink => 'Ссылка-приглашение';

  @override
  String get memberRemovePageTitle => 'Удалить участников';

  @override
  String get memberRemovePageRemove => 'Удалить';

  @override
  String get chatPageSelectionWarning =>
      'Нельзя переслать или сохранить аудио/пересланные/неуспешные сообщения в режиме выбора.';

  @override
  String get chatPageCantFindFileWarning => 'Файл не найден';

  @override
  String get chatPageCantFindFileWarningContent =>
      'Возможно, файл удалён. Отправьте новое сообщение.';

  @override
  String get chatPageCantFindImageWarning => 'Файл изображения не найден';

  @override
  String get chatPageCantFindImageWarningContent =>
      'Возможно, изображение удалено. Отправьте новое сообщение.';

  @override
  String get chatPageResendWarning => 'Повторная отправка сообщения';

  @override
  String get chatPageResendWarningContent =>
      'Повторно отправить это сообщение?';

  @override
  String get savedPageDeleteTitle => 'Удалить сохранённый элемент';

  @override
  String get savedPageDeleteContent =>
      'Вы уверены, что хотите удалить этот сохранённый элемент?';

  @override
  String get savedPageDeleteErrorTitle =>
      'Ошибка удаления сохранённого элемента';

  @override
  String get savedPageDeleteErrorContent =>
      'Произошла ошибка при удалении сохранённого элемента.';

  @override
  String get magicLinkLoginSendError => 'Ошибка Magic Link';

  @override
  String get magicLinkLoginSendErrorContent =>
      'Произошла ошибка при отправке magic-ссылки на указанный email. Попробуйте снова или сообщите о проблеме.';

  @override
  String get appQrCodeScanPageInvalidCodeTitle => 'Недействительный QR-код';

  @override
  String get appQrCodeScanPageInvalidCodeContent =>
      'Запросите новую ссылку-приглашение или проверьте сеть.';

  @override
  String get settingsAboutPageNetworkError => 'Ошибка сети';

  @override
  String get settingsAboutPageNetworkErrorContent =>
      'VoceChat не может получить информацию о последней версии. Попробуйте позже.';

  @override
  String get chatsBarNetworkError => 'Ошибка сети';

  @override
  String get chatsBarNetworkErrorContent =>
      'Проверьте настройки сети или попробуйте войти снова.';

  @override
  String get chatsBarLoginStatusExpired => 'Сессия истекла';

  @override
  String get chatsBarLoginStatusExpiredContent => 'Пожалуйста, войдите снова.';

  @override
  String get filePageCantOpenFile => 'Не удаётся открыть файл';

  @override
  String get filePageCantOpenFileContent =>
      'VoceChat не поддерживает этот тип файла. Откройте его в другом приложении.';

  @override
  String get filePageDownloadFailed => 'Ошибка загрузки';

  @override
  String get filePageDownloadFailedContent =>
      'VoceChat не может загрузить этот файл. Возможно, он удалён с сервера.';

  @override
  String get filePageCantFindFile => 'Файл не найден';

  @override
  String get filePageCantFindFileContent =>
      'VoceChat не может найти этот файл на устройстве или на сервере. Возможно, он удалён.';

  @override
  String get chatTextFieldCameraMicrophonePermission =>
      'VoceChat требуются разрешения на камеру и микрофон';

  @override
  String get chatTextFieldCameraMicrophonePermissionContent =>
      'Выдайте разрешения на камеру и микрофон для отправки фото и видео.';

  @override
  String get chatTextFieldPhotoPermission =>
      'VoceChat требуется доступ к галерее';

  @override
  String get chatTextFieldPhotoPermissionContent =>
      'Перейдите в настройки -> VoceChat и выдайте разрешение.';

  @override
  String get loginSessionExpires => 'Сессия истекла';

  @override
  String get loginSessionExpiresContent =>
      'Если вы не входили с другого устройства, немедленно смените пароль или обратитесь к администраторам сервера.';

  @override
  String get loginError => 'Ошибка входа';

  @override
  String get loginErrorContent401 => 'Неверный аккаунт или пароль.';

  @override
  String get loginErrorContent403 => 'Этот способ входа не поддерживается.';

  @override
  String get loginErrorContent404 => 'Пользователь не существует.';

  @override
  String get loginErrorContent409 => 'Конфликт email.';

  @override
  String get loginErrorContent423 => 'Пользователь заблокирован.';

  @override
  String get loginErrorContent451 =>
      'Проблема с лицензией. Обратитесь к администратору сервера.';

  @override
  String get loginErrorContentOther => 'Во время входа произошла ошибка.';

  @override
  String get loginErrorCopy => 'Скопировать ошибку';

  @override
  String get appTextSelectionControlPasteImage =>
      'Вставить и отправить изображение';

  @override
  String get fcmError => 'Ошибка FCM';

  @override
  String get fcmErrorContent => 'Не удалось настроить FCM.';

  @override
  String get fcmErrorCopyErrorLog => 'Скопировать лог ошибки';

  @override
  String get invitationLinkViewSend => 'Отправьте ссылку-приглашение друзьям.';

  @override
  String get noFCMTokenLoginTitle => 'Push-уведомления';

  @override
  String get noFCMTokenLoginDes =>
      'Вход будет продолжен, но push-уведомления будут недоступны. Проверьте сеть (VoceChat требуется доступ к сервисам Google).';

  @override
  String get noFCMTokenReloadTitle => 'Push-уведомления';

  @override
  String get noFCMTokenReloadDes =>
      'Не удалось зарегистрировать данные устройства. Push-уведомления будут недоступны. Проверьте сеть (VoceChat требуется доступ к сервисам Google).';

  @override
  String get settingsPageMyInfo => 'Мой профиль';

  @override
  String get settingsPageAccountSettings => 'Настройки аккаунта';

  @override
  String get settingsPageAbout => 'О приложении';

  @override
  String get settingsPageLogout => 'Выйти';
}

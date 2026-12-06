// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'wasla_strings.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class WaslaStringsEs extends WaslaStrings {
  WaslaStringsEs([String locale = 'es']) : super(locale);

  @override
  String get brand => 'Wasla';

  @override
  String get devices => 'Dispositivos';

  @override
  String get files => 'Archivos';

  @override
  String get connected => 'Conectado';

  @override
  String get offline => 'Sin conexión';

  @override
  String get unpaired => 'Sin vincular';

  @override
  String get needPhone => 'Conecta el teléfono para explorar los archivos.';

  @override
  String get openDevices => 'Abrir dispositivos';

  @override
  String get sharedFolders => 'Carpetas compartidas';

  @override
  String get shareHint =>
      'Elige las carpetas que el ordenador puede explorar y en las que puede copiar archivos.';

  @override
  String get unshare => 'Dejar de compartir';

  @override
  String get chooseFolder => 'Elegir carpeta';

  @override
  String get fileTransfers => 'Transferencia de archivos';

  @override
  String get background => 'Continuar en segundo plano';

  @override
  String get backgroundHint =>
      'Wasla continúa al cambiar de aplicación y se reconecta cuando el ordenador vuelve a la red.';

  @override
  String get notices => 'Avisos al terminar';

  @override
  String get noticesOn => 'Activados en este teléfono';

  @override
  String get noticesOff => 'Desactivados en este teléfono';

  @override
  String get pairQr => 'Código QR de vinculación de Wasla';

  @override
  String get onlineNow => 'Conectado ahora';

  @override
  String get waiting => 'Esperando al dispositivo vinculado';

  @override
  String get newDevice => 'Vincular otro dispositivo';

  @override
  String get pairPhone => 'Vincula el teléfono y el ordenador';

  @override
  String get encryptedLocal => 'La conexión está cifrada en tu red local.';

  @override
  String get openPeer =>
      'Abre Wasla en el otro dispositivo y conéctalo a la misma red.';

  @override
  String get scanFromPhone =>
      'Abre Wasla en el teléfono y escanea el código desde la misma red.';

  @override
  String get scanFromPc =>
      'Abre Wasla en Windows y escanea su código de vinculación.';

  @override
  String get unpair => 'Desvincular';

  @override
  String get unpairAsk => '¿Desvincular este dispositivo?';

  @override
  String get unpairHint =>
      'Necesitarás un código nuevo para volver a conectar los dispositivos.';

  @override
  String get pairing => 'Vinculando…';

  @override
  String get scanQr => 'Escanear código';

  @override
  String get renewQr => 'Renovar código';

  @override
  String get scanPc => 'Escanear el código del ordenador';

  @override
  String get phone => 'Teléfono';

  @override
  String get computer => 'Ordenador';

  @override
  String get fromPhone => 'Del teléfono al ordenador';

  @override
  String get fromComputer => 'Del ordenador al teléfono';

  @override
  String get receivedPhone => 'Recibido del teléfono';

  @override
  String get sentPhone => 'Enviado al teléfono';

  @override
  String get pickWithinDrive =>
      'Elige una carpeta dentro de la unidad para enviarla.';

  @override
  String get nameUsed => 'El nombre ya existe';

  @override
  String get keepBothHint =>
      'Conserva ambas copias añadiendo un número al nombre nuevo.';

  @override
  String get keepBoth => 'Conservar ambas';

  @override
  String get chooseComputerFolder => 'Elegir carpeta del ordenador';

  @override
  String get refresh => 'Actualizar';

  @override
  String get parentFolder => 'Carpeta superior';

  @override
  String get choosePcDestination => 'Elige un destino en el ordenador';

  @override
  String get shareRefresh =>
      'Comparte una carpeta desde el teléfono y pulsa Actualizar.';

  @override
  String get emptyFolder => 'Esta carpeta está vacía';

  @override
  String get toComputer => 'Al ordenador';

  @override
  String get toPhone => 'Al teléfono';

  @override
  String get copyToComputer => 'Copiar al ordenador';

  @override
  String get copyToPhone => 'Copiar al teléfono';

  @override
  String get sendFolder => 'Enviar carpeta del ordenador';

  @override
  String get sendOpenFolder => 'Enviar la carpeta abierta al teléfono';

  @override
  String get cancelTransfer => 'Cancelar transferencia';

  @override
  String get hideResult => 'Ocultar resultado';

  @override
  String get nameValid => 'Introduce un nombre de carpeta válido.';

  @override
  String get createOnPhone => 'Crear carpeta en el teléfono';

  @override
  String get folderName => 'Nombre de la carpeta';

  @override
  String get back => 'Atrás';

  @override
  String get creating => 'Creando…';

  @override
  String get create => 'Crear';

  @override
  String get copyWhere => '¿Dónde quieres copiarlo en el teléfono?';

  @override
  String get createHere => 'Crear carpeta aquí';

  @override
  String get refreshFolders => 'Actualizar carpetas';

  @override
  String get shareFirst =>
      'Elige una carpeta para compartir en Wasla en el teléfono y pulsa Actualizar.';

  @override
  String get noSubfolders => 'No hay subcarpetas aquí.';

  @override
  String get shareAnother =>
      'Para añadir otra ubicación, compártela en Wasla desde el teléfono y actualiza la lista.';

  @override
  String get readOnly =>
      'Esta ubicación es de solo lectura. Elige otra carpeta.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get copyHere => 'Copiar aquí';

  @override
  String get connectionLost => 'Se perdió la conexión';

  @override
  String get largeMessage => 'Mensaje demasiado grande';

  @override
  String get listFailed => 'No se pudo actualizar la carpeta';

  @override
  String get cancelled => 'Transferencia cancelada';

  @override
  String get folderDepth => 'Demasiados niveles de carpetas';

  @override
  String get sizeChanged =>
      'El tamaño del archivo cambió durante la transferencia';

  @override
  String get saveFailed => 'No se pudo guardar la copia en esta carpeta';

  @override
  String get file => 'Archivo';

  @override
  String get discoveryUnavailable =>
      'La detección de dispositivos no está disponible ahora.';

  @override
  String get unavailableRequest => 'Solicitud no disponible';

  @override
  String get pairFailed => 'No se pudo vincular';

  @override
  String get expired => 'El código ha caducado';

  @override
  String get notPaired => 'Este dispositivo no está vinculado';

  @override
  String get scanWasla => 'Escanea el código de Wasla en el ordenador';

  @override
  String get incompletePair => 'Vinculación incompleta';

  @override
  String get unreachable => 'No se pudo acceder al ordenador en la red local';

  @override
  String cameraError(String detail) {
    return 'No se pudo abrir la cámara. $detail';
  }

  @override
  String setupError(String detail) {
    return 'No se pudo preparar la conexión. $detail';
  }

  @override
  String createError(String detail) {
    return 'No se pudo crear la carpeta. $detail';
  }

  @override
  String openError(String detail) {
    return 'No se pudo abrir la carpeta. $detail';
  }

  @override
  String copyItem(String name) {
    return 'Copiar $name';
  }

  @override
  String completedTo(String path, String name) {
    return 'Copiado en $path · $name';
  }

  @override
  String completedPhone(String path, String name) {
    return 'Copiado al teléfono · $path / $name';
  }

  @override
  String cancelledItem(String name) {
    return 'Transferencia cancelada · $name';
  }

  @override
  String failedItem(String name, String detail) {
    return 'No se pudo transferir $name · $detail';
  }

  @override
  String get language => 'Idioma';

  @override
  String get guide => 'Guía de uso';

  @override
  String get next => 'Siguiente';

  @override
  String get done => 'Listo';

  @override
  String get restart => 'Repetir guía';

  @override
  String stepCount(String step, String total) {
    return 'Paso $step de $total';
  }

  @override
  String get demo => 'Práctica con archivos de ejemplo';

  @override
  String get guidePair => 'Vincula tus dispositivos';

  @override
  String get guidePairHint =>
      'Conecta ambos dispositivos a la misma red Wi-Fi. Abre Wasla en Windows y escanea su código con Wasla en el teléfono. Los archivos se transfieren por la red local cifrada.';

  @override
  String get guideGrant => 'Comparte una carpeta del teléfono';

  @override
  String get guideGrantHint =>
      'En el teléfono, elige una carpeta y permite que Wasla la use. Selecciona una carpeta de ejemplo para practicar.';

  @override
  String get guideCopy => 'Copia una carpeta del ordenador';

  @override
  String get guideCopyHint =>
      'En Windows, elige «Enviar carpeta del ordenador» y selecciona el origen. Abre la carpeta compartida del teléfono y pulsa «Copiar aquí». Prueba el botón de abajo.';

  @override
  String get guideBack => 'Recibe archivos en segundo plano';

  @override
  String get guideBackHint =>
      'Para copiar en sentido contrario, abre la carpeta compartida en el panel del teléfono en Windows y pulsa «Al ordenador». Activa los avisos en el teléfono. El modo en segundo plano permite seguir transfiriendo al cambiar de aplicación.';

  @override
  String sampleSaved(String path) {
    return 'Ejemplo copiado a $path';
  }

  @override
  String get trayOpen => 'Abrir Wasla';

  @override
  String get trayExit => 'Salir de Wasla';

  @override
  String get bgTitle => 'Wasla se ejecuta en segundo plano';

  @override
  String get trayHint =>
      'Abre Wasla desde el área de notificación o elige Salir para cerrarlo.';

  @override
  String get transferChannel => 'Transferencias completadas';

  @override
  String get connChannel => 'Conexión en segundo plano';

  @override
  String get fromPcNotice => 'Recibido del ordenador';

  @override
  String get toPcNotice => 'Enviado al ordenador';

  @override
  String get bgHint =>
      'Listo para conectar con el ordenador vinculado y transferir archivos';

  @override
  String get bgStop => 'Detener el modo en segundo plano';

  @override
  String get grantGone => 'Esta carpeta ya no está compartida';

  @override
  String get missingFolder => 'Carpeta no disponible';

  @override
  String get invalidName => 'Nombre no válido';

  @override
  String get partial => 'Archivo incompleto';

  @override
  String get commitError => 'No se pudo guardar el archivo';

  @override
  String get folder => 'Carpeta';

  @override
  String get openPhone => 'Abre Wasla en el teléfono';

  @override
  String get fileAccess => 'No se pudo acceder al archivo';

  @override
  String get favorites => 'Destinos favoritos';

  @override
  String get pinFolder => 'Guardar en favoritos';

  @override
  String get unpinFolder => 'Quitar de favoritos';

  @override
  String get openFolder => 'Abrir carpeta';

  @override
  String get resumeCopy => 'Continuar transferencia';

  @override
  String get pendingCopy => 'Transferencia pendiente';

  @override
  String get discardJob => 'Descartar esta transferencia';

  @override
  String get discardHint =>
      'Los archivos ya copiados se conservarán en el destino.';

  @override
  String get photoImport => 'Importar solo fotos nuevas';

  @override
  String get photoSource => 'Elige la carpeta de fotos del teléfono';

  @override
  String get useFolder => 'Usar esta carpeta';

  @override
  String get checkPhotos => 'Buscar fotos nuevas';

  @override
  String get checkingPhotos => 'Comparando fotos…';

  @override
  String photosReady(String count) {
    return 'Fotos nuevas: $count';
  }

  @override
  String get copyNow => 'Copiar ahora';

  @override
  String get changeFolders => 'Cambiar carpetas';

  @override
  String get stopPhotoPair => 'Desvincular carpetas';

  @override
  String get shareFromApps => 'Compartir desde otra aplicación';

  @override
  String get sendToPc => 'Enviar al ordenador vinculado';

  @override
  String shareCount(String count) {
    return 'Elementos seleccionados: $count';
  }

  @override
  String get shareQueued => 'Esperando la recepción en el ordenador';

  @override
  String get receiveShare => 'Recibir archivos compartidos';

  @override
  String get explorerShare => 'Enviar la selección al teléfono';

  @override
  String get fileTools => 'Herramientas de transferencia';

  @override
  String get selectLocation => 'Elige una carpeta del ordenador';

  @override
  String photosDone(String count) {
    return 'Fotos nuevas copiadas: $count';
  }

  @override
  String get confirmFavorites =>
      'Elige un favorito o explora las carpetas del teléfono.';

  @override
  String get sendWithWasla => 'Enviar con Wasla';
}

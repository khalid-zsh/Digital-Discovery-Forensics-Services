import 'dart:io';

void shutDownPC(){
  if (Platform.isWindows){
    Process.run('shutdown', ['/s', '/f' ,'/t', '0']);
  }
}
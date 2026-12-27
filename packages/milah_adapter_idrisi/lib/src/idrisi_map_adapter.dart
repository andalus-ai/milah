import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:milah_core/milah_core.dart';
class IdrisiMapAdapter implements MapBackendAdapter {
 IdrisiMapAdapter({required this.baseUri,http.Client? client,this.apiPrefix='/v1',Map<String,String> headers=const {}}):_client=client??http.Client(),_headers=Map.unmodifiable(headers);
 final Uri baseUri; final http.Client _client; final String apiPrefix; final Map<String,String> _headers;
 @override String get id=>'idrisi'; @override String get displayName=>'Idrisi';
 Uri _endpoint(String path,[Map<String,String>? query]){final p=apiPrefix.startsWith('/')?apiPrefix:'/$apiPrefix';final s=path.startsWith('/')?path:'/$path';final b=baseUri.path.endsWith('/')?baseUri.path.substring(0,baseUri.path.length-1):baseUri.path;return baseUri.replace(path:'$b$p$s',queryParameters:query);}
 Future<dynamic> _getJson(Uri uri) async{final r=await _client.get(uri,headers:{'Accept':'application/json',..._headers});if(r.statusCode<200||r.statusCode>=300)throw MapBackendException(statusCode:r.statusCode,message:'Idrisi request failed (${r.statusCode}).',uri:uri);try{return jsonDecode(r.body);}on FormatException{throw MapBackendException(statusCode:r.statusCode,message:'Idrisi returned invalid JSON.',uri:uri);}}
 @override Future<List<MapDataset>> listDatasets({int limit=50,int offset=0})async{final p=await _getJson(_endpoint('/catalog/datasets',{'limit':'${limit.clamp(1,100)}','offset':'${offset<0?0:offset}'}));if(p is! List)throw const FormatException('Expected dataset array.');return p.map((e)=>MapDataset.fromJson(e as Map<String,dynamic>)).toList(growable:false);}
 @override Future<MapTileCatalog> getTileCatalog(String slug)async{final p=await _getJson(_endpoint('/catalog/datasets/${Uri.encodeComponent(slug)}/tile-catalog'));return MapTileCatalog.fromJson(p as Map<String,dynamic>);}
 Uri resolveServiceUrl(String path){final u=Uri.parse(path);return u.hasScheme?u:baseUri.resolveUri(u);} void close()=>_client.close();
}
class MapBackendException implements Exception{const MapBackendException({required this.statusCode,required this.message,required this.uri});final int statusCode;final String message;final Uri uri;@override String toString()=>'MapBackendException($statusCode): $message [$uri]';}

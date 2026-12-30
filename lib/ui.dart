import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'demo_state.dart';
import 'features.dart';

const forest=Color(0xFF1F6047), ink=Color(0xFF172F27), muted=Color(0xFF64776C), paper=Color(0xFFF5F7F2), line=Color(0xFFE0E8DE), mint=Color(0xFFE4F1DE), sand=Color(0xFFFFEDD1), sky=Color(0xFFE3EEF6), rose=Color(0xFFFBE8E2);
Widget brand()=>Row(mainAxisSize:MainAxisSize.min,children:[
  Container(width:40,height:40,decoration:BoxDecoration(color:forest,borderRadius:BorderRadius.circular(13)),child:const Icon(Icons.eco_outlined,color:Colors.white,size:24)),
  const SizedBox(width:10),const Text('AgriTwin',style:TextStyle(fontWeight:FontWeight.w900,fontSize:21,letterSpacing:-.6,color:ink)),
  const SizedBox(width:3),const Text('AI',style:TextStyle(fontWeight:FontWeight.w800,color:forest,fontSize:17)),
]);
Widget pageList(List<Widget> children)=>ListView(padding:const EdgeInsets.fromLTRB(18,12,18,28),children:children.expand((w)=>[w,const SizedBox(height:14)]).toList());
Widget panel(Widget child,{Color? color,EdgeInsetsGeometry padding=const EdgeInsets.all(16)})=>Container(padding:padding,decoration:BoxDecoration(color:color??Colors.white,borderRadius:BorderRadius.circular(19),border:Border.all(color:line)),child:child);
Widget sectionTitle(String title,{String? trailing})=>Row(children:[Expanded(child:Text(title,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800,letterSpacing:-.3,color:ink))),if(trailing!=null)Text(trailing,style:const TextStyle(color:muted,fontSize:12))]);
Widget caption(String text)=>Text(text,style:const TextStyle(color:muted,fontSize:12,height:1.5));
Widget notice(String text,IconData icon,{Color color=sand})=>Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(13)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:ink,size:20),const SizedBox(width:9),Expanded(child:Text(text,style:const TextStyle(fontSize:12,height:1.45,color:ink)))]));
class Pill extends StatelessWidget {
  const Pill(this.label,this.icon,{super.key,this.color=mint});
  final String label;final IconData icon;final Color color;
  @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:6),decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(30)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(icon,size:13,color:forest),const SizedBox(width:5),Text(label,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w600,color:ink))]));
}
Widget statusStrip(DemoState s)=>Row(children:[Pill(s.l('Prototype data'),Icons.science_outlined),const SizedBox(width:7),Flexible(child:Pill(s.l(s.offline?'Offline simulation':'Local demo'),s.offline?Icons.cloud_off:Icons.phone_android,color:s.offline?sand:sky))]);
Widget metric(String title,String value,IconData icon,{String? caption})=>panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Icon(icon,color:forest,size:22),const SizedBox(height:8),Text(title,style:const TextStyle(fontSize:12,color:muted)),const SizedBox(height:3),FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(value,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:ink,letterSpacing:-.6))),if(caption!=null)Text(caption,style:const TextStyle(color:muted,fontSize:10))
]));
Widget lineItem(String label,String value,{bool emphasize=false})=>Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Row(children:[Expanded(child:Text(label,style:TextStyle(color:emphasize?ink:muted,fontWeight:emphasize?FontWeight.w700:FontWeight.w400))),const SizedBox(width:10),Flexible(child:Text(value,textAlign:TextAlign.right,style:TextStyle(color:ink,fontWeight:emphasize?FontWeight.w800:FontWeight.w600)))]));
void toast(BuildContext context,String text)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(text),behavior:SnackBarBehavior.floating));
Future<bool?> confirmDialog(BuildContext context,String title,String desc,{DemoState? state})=>showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(state?.l(title)??title),content:Text(state?.l(desc)??desc),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:Text(state?.l('Cancel')??'Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:Text(state?.l('Confirm')??'Confirm'))]));
Widget actionRow(BuildContext context,DemoState s,String title,String subtitle,IconData icon,String route)=>ListTile(contentPadding:EdgeInsets.zero,leading:Container(width:39,height:39,decoration:BoxDecoration(color:mint,borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:forest,size:21)),title:Text(s.l(title),style:const TextStyle(fontWeight:FontWeight.w700,fontSize:14)),subtitle:Text(s.l(subtitle),style:const TextStyle(fontSize:12,color:muted)),trailing:const Icon(Icons.chevron_right,color:muted),onTap:()=>open(context,s,route));
Widget journeyRow(BuildContext c,DemoState s,int i,String title,String subtitle,IconData icon,String route,bool done)=>ListTile(dense:true,contentPadding:EdgeInsets.zero,leading:CircleAvatar(backgroundColor:done?forest:mint,foregroundColor:done?Colors.white:forest,child:Icon(done?Icons.check:icon,size:20)),title:Text(s.l(title),style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text(s.l(subtitle),style:const TextStyle(fontSize:11,color:muted)),trailing:const Icon(Icons.chevron_right,color:muted,size:19),onTap:()=>open(c,s,route));
class Feature {const Feature(this.en,this.te,this.icon,this.route,this.color);final String en,te,route;final IconData icon;final Color color;}
Widget featureGrid(BuildContext context,DemoState s,List<Feature> f)=>LayoutBuilder(builder:(c,b){
  final w=(b.maxWidth-10)/2;
  return Wrap(spacing:10,runSpacing:10,children:f.map((a)=>SizedBox(width:w,child:InkWell(borderRadius:BorderRadius.circular(17),onTap:()=>open(context,s,a.route),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Container(width:42,height:42,decoration:BoxDecoration(color:a.color,borderRadius:BorderRadius.circular(13)),child:Icon(a.icon,color:forest,size:23)),const Spacer(),const Icon(Icons.north_east,size:14,color:muted)]),
    const SizedBox(height:12),Text(s.tr(a.en,a.te),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:14),maxLines:2,overflow:TextOverflow.ellipsis),
  ]),padding:const EdgeInsets.all(13))))).toList());
});
Widget plotCard(BuildContext c,DemoState s)=>panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  ClipRRect(borderRadius:BorderRadius.circular(13),child:const SizedBox(height:145,width:double.infinity,child:CustomPaint(painter:FieldPainter()))),
  const SizedBox(height:12),Row(children:[Expanded(child:Text(s.l(s.plot),style:const TextStyle(fontSize:20,fontWeight:FontWeight.w800))),Pill(s.l('Sample plot'),Icons.location_on_outlined)]),
  caption(s.l('Illustrative field boundary · not satellite imagery or GPS')),
  lineItem(s.l('Area'),'${s.acres.toStringAsFixed(1)} ${s.l('acres')}'),lineItem(s.l('Soil (estimated)'),s.l(s.soil)),lineItem(s.l('Water source'),s.l(s.water)),lineItem(s.l('Crop'),s.l(s.crop)),
  SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:()=>open(c,s,'farm'),icon:const Icon(Icons.edit_outlined,size:18),label:Text(s.l('Edit farm profile'))))
]));
Widget timeline(DemoState s)=>panel(s.events.isEmpty?Text(s.l('No season activity yet.')):Column(children:s.events.take(15).map((e)=>Padding(padding:const EdgeInsets.symmetric(vertical:9),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.radio_button_checked,color:forest,size:17),const SizedBox(width:10),Expanded(child:Text(e,style:const TextStyle(fontSize:13)))]))).toList()));
Widget fullButton(String label,VoidCallback? action,{IconData? icon})=>SizedBox(width:double.infinity,child:icon==null?FilledButton(onPressed:action,child:Text(label)):FilledButton.icon(onPressed:action,icon:Icon(icon,size:19),label:Text(label)));
Widget progressSteps(List<String> labels,int status,{DemoState? state})=>Column(children:List.generate(labels.length-1,(i){
  final n=i+1, done=status>=n;
  return Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(children:[Icon(done?Icons.check_circle:Icons.radio_button_unchecked,color:done?forest:muted,size:19),const SizedBox(width:10),Expanded(child:Text(state?.l(labels[n])??labels[n],style:TextStyle(fontWeight:done?FontWeight.w700:FontWeight.w400,color:done?ink:muted)))]));
}));
class FieldPainter extends CustomPainter {
  const FieldPainter();
  @override void paint(Canvas canvas,Size size){
    canvas.save();canvas.scale(size.width/360,size.height/205);
    final p=Paint()..color=const Color(0xFFADB78B);canvas.drawRect(const Rect.fromLTWH(0,0,360,205),p);
    final polys=[
      [const Offset(-10,8),const Offset(118,-10),const Offset(167,79),const Offset(31,105)],
      [const Offset(125,-10),const Offset(277,-10),const Offset(263,79),const Offset(176,83)],
      [const Offset(284,-10),const Offset(364,-10),const Offset(364,82),const Offset(272,78)],
      [const Offset(-10,116),const Offset(31,113),const Offset(172,88),const Offset(184,205),const Offset(-10,205)],
      [const Offset(180,91),const Offset(266,86),const Offset(319,205),const Offset(192,205)],
      [const Offset(273,88),const Offset(364,92),const Offset(364,205),const Offset(327,205)],
    ];
    final colors=[const Color(0xFF6C9455),const Color(0xFF8BB45C),const Color(0xFF4C8456),const Color(0xFF396F4C),const Color(0xFF98A95F),const Color(0xFF5E9A61)];
    for(int j=0;j<polys.length;j++){
      final points=polys[j];final path=Path()..moveTo(points.first.dx,points.first.dy);for(final point in points.skip(1)){path.lineTo(point.dx,point.dy);}path.close();
      canvas.drawPath(path,Paint()..color=colors[j]);canvas.save();canvas.clipPath(path);
      final random=math.Random(j+4);
      for(int k=-210;k<430;k+=8){canvas.drawLine(Offset(k.toDouble(),0),Offset(k+95.0,205),Paint()..color=Color.fromARGB(35+random.nextInt(22),12,48,22)..strokeWidth=2.2);}
      canvas.restore();
    }
    final boundary=Path()..moveTo(180,91)..lineTo(266,86)..lineTo(319,202)..lineTo(192,202)..close();
    canvas.drawPath(boundary,Paint()..color=const Color(0xFFF2ECAF)..style=PaintingStyle.stroke..strokeWidth=2.5);
    for(final o in [const Offset(180,91),const Offset(266,86),const Offset(319,202),const Offset(192,202)]){canvas.drawCircle(o,3.3,Paint()..color=Colors.white);}
    final canal=Path()..moveTo(7,-5)..quadraticBezierTo(45,58,6,112)..quadraticBezierTo(-9,157,20,210);
    canvas.drawPath(canal,Paint()..color=const Color(0xFF74ADB3)..style=PaintingStyle.stroke..strokeWidth=7);
    canvas.restore();
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

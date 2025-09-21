import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// 用于调试的日志输出 (开发环境使用)
void debugPrint(String message) {
  // ignore: avoid_print
  print('[DEBUG] $message');
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '生成',
      theme: ThemeData(
        // 使用微博风格的红色主题
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: PostCreationScreen(),
    );
  }
}

// 存储图片数据和尺寸信息
class ImageData {
  String path;
  Uint8List? imageData;
  double width;
  double height;
  bool isSelected;

  ImageData(this.path, this.width, this.height, {this.imageData}) : isSelected = false;
}

class PostCreationScreen extends StatefulWidget {
  const PostCreationScreen({super.key});

  @override
  State<PostCreationScreen> createState() => _PostCreationScreenState();
}

class _PostCreationScreenState extends State<PostCreationScreen> {
  List<ImageData> images = [];
  final TextEditingController _textController = TextEditingController();
  bool showDeleteButtons = true; // 控制所有删除按钮的显示状态

  @override
  void initState() {
    super.initState();
    // 添加一些示例图片
    addSampleImages();
  }

  // 添加示例图片
  void addSampleImages() {
    for (int i = 0; i < 2; i++) {
      const double size = 100.0;
      images.add(ImageData('sample_image_$i.jpg', size, size));
    }
  }

  // 添加图片
  void addImage(String path) {
    debugPrint('开始添加图片: $path');
    // 设置固定大小以确保网格布局一致性
    const double size = 100.0;
    
    setState(() {
      images.add(ImageData(path, size, size));
      
      // 将图片文件名叠加到文本输入框中
      String fileName = path.split('/').last; // 提取文件名
      if (_textController.text.isNotEmpty) {
        _textController.text = '${_textController.text} $fileName';
      } else {
        _textController.text = fileName;
      }
      _textController.selection = TextSelection.fromPosition(
        TextPosition(offset: _textController.text.length),
      );
    });
  }

  // 删除图片
  void removeImage(int index) {
    setState(() {
      images.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('生成', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: ElevatedButton(
              onPressed: () {
                // 发布按钮功能
                debugPrint('点击发布按钮，内容: ${_textController.text}，图片数: ${images.length}');
                
                // 跳转到预览页面，展示发布后的效果
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PostPreviewScreen(
                      content: _textController.text,
                      images: images,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text('生成', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 用户头像和输入框
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.grey[200],
                      child: Icon(Icons.person, color: Colors.grey[400]),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: '分享你的想法...',
                          border: InputBorder.none,
                        ),
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                
                // 图片网格
                if (images.isNotEmpty) SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, // 并排显示三个图片
                    childAspectRatio: 1.0, // 宽高比为1:1
                    crossAxisSpacing: 4.0,
                    mainAxisSpacing: 4.0,
                  ),
                  itemCount: images.length < 9 ? images.length + 1 : 9, // 最多9张图
                  itemBuilder: (context, index) {
                    // 如果是添加按钮且图片数量少于9张
                    if (index == images.length && images.length < 9) {
                      return GestureDetector(
                        onTap: () {
                          debugPrint('点击了添加图片按钮');
                          // 创建一个随机的图片标识符
                          final imageId = DateTime.now().millisecondsSinceEpoch;
                          addImage('image_$imageId.jpg');
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[200]!),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children:[
                                Icon(Icons.add, color: Colors.grey[400]),
                                Text('添加图片', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    
                    final imageData = images[index];
                    return PostImage(
                      imageData: imageData,
                      onRemove: () => removeImage(index),
                      onImageLoaded: (ImageData imageData, String path, Uint8List imageBytes) {
                        setState(() {
                          imageData.path = path;
                          imageData.imageData = imageBytes; // 存储图片字节数据
                        });
                      },
                      showDeleteButton: showDeleteButtons, // 传递是否显示删除按钮的状态给子组件
                    );
                  },
                ),
              ],
            ),
          ),          
        ],
      ),
    );
  }
}

// 发布界面中的图片组件
class PostImage extends StatefulWidget {
  final ImageData imageData;
  final Function() onRemove;
  final Function(ImageData, String, Uint8List) onImageLoaded;
  final bool showDeleteButton; // 从父组件接收是否显示删除按钮的状态

  const PostImage({
    super.key,
    required this.imageData,
    required this.onRemove,
    required this.onImageLoaded,
    required this.showDeleteButton,
  });

  @override
  State<PostImage> createState() => _PostImageState();
}

class _PostImageState extends State<PostImage> {
  
  // 加载本地图片
  Future<void> _loadLocalImage() async {
    debugPrint('开始选择本地图片');
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      debugPrint('选择了图片: ${image.path}');
      // 对于Web平台，我们需要读取图片的字节数据
      final Uint8List imageBytes = await image.readAsBytes();
      
      // 调用回调通知父组件图片已加载
      widget.onImageLoaded(
        widget.imageData, 
        image.path, 
        imageBytes
      );
    } else {
      debugPrint('未选择任何图片');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        children: [
          // 图片容器
          GestureDetector(
            onTap: _loadLocalImage,
            child: Container(
              color: Colors.grey[50],
              width: double.infinity,
              height: double.infinity,
              child: widget.imageData.path.contains('sample_image') || widget.imageData.path.contains('image_')
                  ? Center(
                      child: Text(
                        '点击添加图片',
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : widget.imageData.imageData != null
                      ? Image.memory(
                          widget.imageData.imageData!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        )
                      : Text(
                          '图片加载失败',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
            ),
          ),
          // 删除按钮 - 根据父组件传递的showDeleteButton状态显示或隐藏
          if (widget.showDeleteButton) Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: widget.onRemove,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(Icons.close, size: 12, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 发布预览页面 - 实现横向排列图片功能
class PostPreviewScreen extends StatelessWidget {
  final String content;
  final List<ImageData> images;

  const PostPreviewScreen({
    super.key,
    required this.content,
    required this.images,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('发布预览', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 用户头像和发布内容
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.grey[200],
                  child: Icon(Icons.person, color: Colors.grey[400]),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    content,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            
            // 横向排列的图片区域
            if (images.isNotEmpty) 
              SizedBox(
                height: MediaQuery.of(context).size.height - 200, // 设置高度与页面高度一致（减去其他元素高度）
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: images.map((imageData) {
                      // 计算图片宽度 - 保持原始宽高比
                      double targetHeight = MediaQuery.of(context).size.height - 200;
                      double aspectRatio = imageData.width / imageData.height;
                      double targetWidth = targetHeight * aspectRatio;
                       
                      return Container(
                        height: targetHeight,
                        width: targetWidth,
                        margin: EdgeInsets.only(right: 0), // 没有间距
                        child: Column(
                          children: [
                            // 图片文件名
                            Container(
                              padding: EdgeInsets.all(8.0),
                              alignment: Alignment.centerLeft,
                              width: double.infinity,
                              child: Text(
                                imageData.path.split('/').last, // 提取文件名
                                style: TextStyle(fontSize: 14, color: Colors.black),
                              ),
                            ),
                            
                            // 图片显示
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                height: double.infinity,
                                color: Colors.grey[50],
                                child: imageData.imageData != null
                                    ? Image.memory(
                                        imageData.imageData!,
                                        fit: BoxFit.contain,
                                        width: double.infinity,
                                        height: double.infinity,
                                      )
                                    : Center(
                                        child: Text(
                                          '图片加载失败',
                                          style: TextStyle(color: Colors.red, fontSize: 12),
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const PetCounterApp());
}

class PetCounterApp extends StatelessWidget {
  const PetCounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pet Count',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const PetSelectionHome(),
    );
  }
}

class PetSelectionHome extends StatefulWidget {
  const PetSelectionHome({super.key});

  @override
  State<PetSelectionHome> createState() => _PetSelectionHomeState();
}

class _PetSelectionHomeState extends State<PetSelectionHome> {
  int dogCount = 0;
  int catCount = 0;

  int get totalCount => dogCount + catCount;

  static const String dogImageUrl = 'assets/images/dog.png';
  static const String catImageUrl = 'assets/images/cat.png';

  void _openCounterPage(String petKey){
    Navigator.push(
      context, 
      MaterialPageRoute(
        builder: ((context) => PetCounterDetailPage(
          initialPet: petKey,
          dogCount: dogCount,
          catCount: catCount,
          onUpdateCounts: (newDog, newCat){
            setState(() {
              dogCount = newDog;
              catCount = newCat;
            });
          },
        )
      ),
    ),
    );
  }

  Widget _buildPetOptionCard({
    required String petKey,
    required String title,
    required String imageUrl,
    required int count,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              imageUrl,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 150,
                  color: Colors.grey.shade200,
                  alignment: Alignment.center,
                  child: Icon(
                    petKey == 'dog' ? Icons.pets : Icons.cruelty_free,
                    size: 56,
                    color: Colors.teal,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10,),
          Text(
            '$title ($count ตัว)',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8,),
          FloatingActionButton.extended(
            heroTag: 'select_$petKey',
            onPressed: () => _openCounterPage(petKey), 
            icon: const Icon(Icons.arrow_forward),
            label: Text('เลือก$title'),
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('เลือกรายการสัตว์เลี้ยง'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'กรุณาเลือกรายการสัตว์เลี้ยงที่ต้องการนับ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPetOptionCard(
                  petKey: 'dog', 
                  title: 'สุนัข', 
                  imageUrl: 'assets/images/dog.png', 
                  count: dogCount,
                ),
                const SizedBox(width: 16,),
                _buildPetOptionCard(
                  petKey: 'cat', 
                  title: 'แมว', 
                  imageUrl: 'assets/images/cat.png', 
                  count: catCount,
                ),
              ],
            ),
            const SizedBox(height: 28,),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Text(
                  'จำนวนรวมทั้งหมด $totalCount ตัว (สุนัข $dogCount / แมว $catCount)',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class PetCounterDetailPage extends StatefulWidget {
  final String initialPet;
  final int dogCount;
  final int catCount;
  final void Function(int dogCount, int catCount) onUpdateCounts;
  
  const PetCounterDetailPage({
    super.key,
    required this.initialPet,
    required this.dogCount,
    required this.catCount,
    required this.onUpdateCounts,
  });

  @override
  State<PetCounterDetailPage> createState() => PetCounterDetailPageState();
}

class PetCounterDetailPageState extends State<PetCounterDetailPage> {
  late String selectedPet;
  late int dogCount;
  late int catCount;


  @override
  void initState() {
    super.initState();
    selectedPet = widget.initialPet;
    dogCount = widget.dogCount;
    catCount = widget.catCount;
  }

  int get totalCount => dogCount + catCount;

  void _syncAndSetState(VoidCallback action) {
    setState(action);
    widget.onUpdateCounts(dogCount, catCount);
  }

  void _incrementPet() {
    _syncAndSetState(() {
      if (selectedPet == 'dog') {
        dogCount++;
      } else {
        catCount++;
      }
    });
  }

  void _decrementPet() {
    _syncAndSetState(() {
      if (selectedPet == 'dog' && dogCount > 0) {
        dogCount--;
      } else if (selectedPet == 'cat' && catCount > 0) {
        catCount--;
      }
    });
  }

  void _resetAll() {
    _syncAndSetState(() {
      dogCount = 0;
      catCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDog = selectedPet == 'dog';
    final String label = isDog ? 'สุนัข' : 'แมว';
    final String imageUrl = isDog
        ? _PetSelectionHomeState.dogImageUrl
        : _PetSelectionHomeState.catImageUrl;

    return Scaffold(
      appBar: AppBar(
        title: Text('นับจำนวน: $label'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'กำลังนับ: $label',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  imageUrl,
                  width: 220,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 220,
                      height: 180,
                      color: Colors.grey.shade200,
                      alignment: Alignment.center,
                      child: Icon(
                        isDog ? Icons.pets : Icons.cruelty_free,
                        size: 72,
                        color: Colors.teal,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'จำนวนสุนัข: $dogCount ตัว',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'จำนวนแมว: $catCount ตัว',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const Divider(height: 20),
                      Text(
                        'จำนวนรวมทั้งหมด: $totalCount ตัว',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.extended(
                heroTag: 'detail_dog',
                onPressed: () => setState(() => selectedPet = 'dog'),
                backgroundColor: isDog ? Colors.teal : null,
                foregroundColor: isDog ? Colors.white : null,
                icon: const Icon(Icons.pets),
                label: const Text('สุนัข'),
              ),
              const SizedBox(width: 10),
              FloatingActionButton.extended(
                heroTag: 'detail_cat',
                onPressed: () => setState(() => selectedPet = 'cat'),
                backgroundColor: !isDog ? Colors.teal : null,
                foregroundColor: !isDog ? Colors.white : null,
                icon: const Icon(Icons.cruelty_free),
                label: const Text('แมว'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton(
                heroTag: 'detail_add',
                onPressed: _incrementPet,
                tooltip: 'เพิ่มทีละ 1',
                child: const Icon(Icons.add),
              ),
              const SizedBox(width: 10),
              FloatingActionButton(
                heroTag: 'detail_minus',
                onPressed: _decrementPet,
                tooltip: 'ลดทีละ 1',
                child: const Icon(Icons.remove),
              ),
              const SizedBox(width: 10),
              FloatingActionButton.extended(
                heroTag: 'detail_reset',
                onPressed: _resetAll,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}



// class PetCounterPage extends StatefulWidget {
//   const PetCounterPage({super.key});

//   @override
//   State<PetCounterPage> createState() => _PetCounterPageState();
// }

// class _PetCounterPageState extends State<PetCounterPage> {
//   String selectedPet = 'dog';
//   int dogCount = 0;
//   int catCount = 0;

//   int get totalCount => dogCount + catCount;

//   void _selectPet(String pet){
//     setState(() {
//       selectedPet = pet;
//     });
//   }

//   void _incrementPet(){
//     setState(() {
//       if (selectedPet == 'dog'){
//         dogCount++;
//       }else{
//         catCount++;
//       }
//     });
//   }

//   void _decrementPet(){
//     setState(() {
//       if (selectedPet == 'dog' && dogCount > 0){
//         dogCount--;
//       }else if (selectedPet == 'cat' && catCount > 0){
//         catCount--;
//       }
//     });
//   }

//   void _resetAll(){
//     setState(() {
//       dogCount = 0;
//       catCount = 0;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final String selectedLabel = selectedPet == 'dog' ? 'สุนัข' : 'แมว';
//     final String imageUrl = selectedPet == 'dog'
//         ? 'https://inwfile.com/s-cp/2k29mw.jpg'
//         : 'https://assets.brandinside.asia/uploads/2018/04/cat-cat-cat.jpg';

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Pet Count'),
//         centerTitle: true,
//       ),
//       body: Center(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text(
//                 'กำลังเลือก: $selectedLabel',
//                 style: Theme.of(context).textTheme.titleMedium,
//               ),
//               const SizedBox(height: 12,),
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(16),
//                 child: Image.network(
//                   selectedPet == 'dog'
//                     ? 'https://inwfile.com/s-cp/2k29mw.jpg'
//                     : 'https://assets.brandinside.asia/uploads/2018/04/cat-cat-cat.jpg',
//                   width: 220,
//                   height: 180,
//                   fit: BoxFit.cover,
//                   errorBuilder: (context, error, stackTrace){
//                     return Container(
//                       width: 220,
//                       height: 180,
//                       color: Colors.grey.shade200,
//                       alignment: Alignment.center,
//                       child: Icon(
//                         selectedPet == 'dog' ? Icons.pets : Icons.cruelty_free,
//                         size: 72,
//                         color: Colors.teal,
//                       )
//                     );
//                   },
//                 ),
//               ),
//               const SizedBox(height: 24,),
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     children: [
//                       Text(
//                         'จำนวนสุนัข: $dogCount ตัว',
//                         style: const TextStyle(fontSize: 18),
//                       ),
//                       const SizedBox(height: 6,),
//                       Text(
//                         'จำนวนแมว: $catCount ตัว',
//                         style: const TextStyle(fontSize: 18),
//                       ),
//                       const Divider(height: 20,),
//                       Text(
//                         'จำนวนรวมทั้งหมด: $totalCount ตัว',
//                         style: const TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       )
//                     ],
//                   ),
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//       floatingActionButton: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           FloatingActionButton.extended(
//           heroTag: 'btn_dog',
//           onPressed: () => _selectPet('dog'),
//           backgroundColor: selectedPet == 'dog' ? Colors.teal : null,
//           foregroundColor: selectedPet == 'dog' ? Colors.white : null,
//           icon: const Icon(Icons.pets),
//           label: const Text('สุนัข'),
//           ),
//           const SizedBox(width: 10,),
//           FloatingActionButton.extended(
//             heroTag: 'btn_cat', 
//             onPressed: () => _selectPet('cat'),
//             backgroundColor: selectedPet == 'cat' ? Colors.teal : null,
//           foregroundColor: selectedPet == 'cat' ? Colors.white : null,
//           icon: const Icon(Icons.cruelty_free),
//           label: const Text('แมว'),
//           ),
//       const SizedBox(height: 12,),
//       Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           FloatingActionButton(
//             heroTag: 'btn_add',
//             onPressed: _incrementPet,
//             tooltip: 'เพิ่มทีละ 1',
//             child: const Icon(Icons.add),
//           ),
//           const SizedBox(width: 10,),
//           FloatingActionButton(
//             heroTag: 'btn_minus',
//             onPressed: _decrementPet,
//             tooltip: 'ลดทีละ 1',
//             child: const Icon(Icons.remove),
//           ),
//           const SizedBox(width: 10,),
//           FloatingActionButton.extended(
//             heroTag: 'btn_reset',
//             onPressed: _resetAll, 
//             label: const Text('Reset'),
//           ),
//         ],
//       ),
//         ],
//       ),
//     );
// }
// }
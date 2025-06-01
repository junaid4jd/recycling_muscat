import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycle_muscat_app_flutter/provider/nearby_places_provider.dart';

class RecyclingCentersScreen extends StatefulWidget {
  const RecyclingCentersScreen({super.key});

  @override
  State<RecyclingCentersScreen> createState() => _RecyclingCentersScreenState();
}

class _RecyclingCentersScreenState extends State<RecyclingCentersScreen>  {

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final provider = Provider.of<NearbyPlacesProvider>(context, listen: false);
      provider.clearPlaces(); // Call with empty string or default query
      provider.searchPlaces('recycling centers nearby');
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Map Image with Pins
            Stack(
              children: [
                Image.asset(
                  'assets/images/map.png', // Replace with your map image
                  width: double.infinity,
                  height: 240,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 50,
                  left: 10,
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.8),
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ),


                Padding(
                  padding: const EdgeInsets.only(top: 230),
                  child: Container(
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 20,
                          ),
                          SearchBar(),
                          SizedBox(
                            height: 10,
                          ),
                          Consumer<NearbyPlacesProvider>(
                            builder: (context, provider, _) {
                              if (provider.isLoading) {
                                return Center(child: CircularProgressIndicator());
                              }

                              if (provider.places.isEmpty) {
                                return SizedBox(
                                    height: 200,
                                    width: 200,
                                    child: Center(child: const Text("No results found.")));
                              }

                              return ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: provider.places.length,
                                itemBuilder: (context, index) {
                                  final place = provider.places[index];
                                  return RecyclingCenterCard(
                                    name: place.name,
                                    location: place.address,
                                    status: place.status, // default for now
                                    materials: ["Paper", "Plastic", "Metal"], // dummy
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // List of Centers

          ],
        ),
      ),
    );
  }
}

class SearchBar extends StatefulWidget {
  @override
  _SearchBarState createState() => _SearchBarState();
}

class _SearchBarState extends State<SearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<NearbyPlacesProvider>(context, listen: false);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: TextField(
        controller: _controller,
        onSubmitted: (value) {
          provider.searchPlaces(value);
        },
        decoration: InputDecoration(
          icon: Icon(Icons.search, color: Colors.grey),
          hintText: 'Search recycling centers',
          border: InputBorder.none,
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.clear, color: Colors.grey),
            onPressed: () {
              _controller.clear();
              provider.clearPlaces();
              setState(() {});  // rebuild to hide clear button
            },
          )
              : null,
        ),
        onChanged: (text) {
          setState(() {}); // update clear button visibility
        },
      ),
    );
  }
}


class RecyclingCenterCard extends StatelessWidget {
  final String name;
  final String location;
  final String status;
  final List<String> materials;

  const RecyclingCenterCard({
    required this.name,
    required this.location,
    required this.status,
    required this.materials,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                    width: MediaQuery.of(context).size.width*0.7,
                    child: Text(name, style: Theme.of(context).textTheme.titleMedium)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: status == "Open" ? Colors.green[50] : Colors.red[50],
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: status == "Open" ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(child: Text(location, style: TextStyle(color: Colors.grey))),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: materials.map((m) => _MaterialChip(m)).toList(),
            )
          ],
        ),
      ),
    );
  }

  Color getColor(String title) {
    switch (title) {
      case "Paper":
        return Colors.blue;
      case "Plastic":
        return Colors.orange;
      case "Metal":
        return Colors.grey;
      case "Glass":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _MaterialChip(String material) {
    Color color;
    switch (material) {
      case "Paper":
        color = Colors.blue[50]!;
        break;
      case "Plastic":
        color = Colors.amber[50]!;
        break;
      case "Metal":
        color = Colors.grey[50]!;
        break;
      case "Glass":
        color = Colors.red[50]!;
        break;
      default:
        color = Colors.grey[50]!;
    }

    return Chip(
      shape: StadiumBorder(), // fully rounded without borders
      elevation: 0, // removes shadow
      shadowColor: Colors.transparent, // ensures no visible edge
      side: BorderSide.none,
      backgroundColor: color,
      label: Text(material,style: TextStyle(color: getColor(material)),),
    );
  }
}

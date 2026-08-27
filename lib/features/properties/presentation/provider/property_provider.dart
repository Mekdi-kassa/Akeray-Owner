import 'package:flutter/foundation.dart';
import '../../service/property_service.dart';
import '../../service/models/property_model.dart';

class PropertyProvider extends ChangeNotifier {
  final PropertyService _propertyService = PropertyService();

  bool _isLoading = false;
  String? _errorMessage;
  List<PropertyModel> _properties = [];
  PropertyStatsSummary _stats = const PropertyStatsSummary();
  PropertyModel? _selectedProperty;
  String _filter = 'All';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<PropertyModel> get properties => _properties;
  PropertyStatsSummary get stats => _stats;
  PropertyModel? get selectedProperty => _selectedProperty;
  String get filter => _filter;

  List<PropertyModel> get filteredProperties {
    if (_filter == 'Active') {
      return _properties.where((p) => p.enabled || p.status.toLowerCase() == 'active').toList();
    } else if (_filter == 'Inactive') {
      return _properties.where((p) => !p.enabled || p.status.toLowerCase() == 'inactive').toList();
    }
    return _properties;
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> fetchProperties({String? ownerId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _properties = await _propertyService.getProperties(ownerId: ownerId);
      _stats = await _propertyService.getPropertyStats(
        ownerId: ownerId,
        cachedProperties: _properties,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchPropertyDetails(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedProperty = await _propertyService.getProperty(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createProperty(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newProperty = await _propertyService.createProperty(data);
      _properties.insert(0, newProperty);
      _stats = await _propertyService.getPropertyStats(
        ownerId: data['ownerId'],
        cachedProperties: _properties,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> addUnit(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final unit = await _propertyService.addUnit(data);
      if (_selectedProperty != null && unit.propertyId == _selectedProperty!.id) {
        _selectedProperty!.units.add(unit);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}

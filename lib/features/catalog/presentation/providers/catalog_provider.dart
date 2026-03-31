import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/perfume.dart';

// Mock Provider para listar perfumes
final catalogProvider = FutureProvider<List<Perfume>>((ref) async {
  // Simula o tempo de rede
  await Future.delayed(const Duration(seconds: 1));
  
  return [
    const Perfume(
      id: '1',
      name: 'Oud Wood',
      brand: 'Tom Ford',
      description: 'Uma composição rara e exótica que mistura madeira de oud com especiarias preciosas.',
      price: 1850.00,
      imageUrl: 'https://images.unsplash.com/photo-1594035910387-fea47794261f?q=80&w=600&auto=format&fit=crop',
      topNotes: ['Pimenta Rosa', 'Cardamomo'],
      middleNotes: ['Madeira de Oud', 'Sândalo', 'Vetiver'],
      baseNotes: ['Fava Tonka', 'Baunilha', 'Âmbar'],
    ),
    const Perfume(
      id: '2',
      name: 'Baccarat Rouge 540',
      brand: 'Maison Francis Kurkdjian',
      description: 'Luminoso e sofisticado, ele se assenta na pele como um sopro floral, ambarado e amadeirado.',
      price: 2450.00,
      imageUrl: 'https://images.unsplash.com/photo-1592945403244-b3fbafd7f539?q=80&w=600&auto=format&fit=crop',
      topNotes: ['Jasmim', 'Açafrão'],
      middleNotes: ['Amberwood', 'Ambergris'],
      baseNotes: ['Resina de Abeto', 'Cedro'],
    ),
    const Perfume(
      id: '3',
      name: 'Santal 33',
      brand: 'Le Labo',
      description: 'Uma fragrância inebriante que combina madeiras com notas picantes, couro e musgo.',
      price: 1680.00,
      imageUrl: 'https://images.unsplash.com/photo-1588405748880-12d1d2a59f75?q=80&w=600&auto=format&fit=crop',
      topNotes: ['Violeta', 'Cardamomo'],
      middleNotes: ['Íris', 'Papiro', 'Ambroxan'],
      baseNotes: ['Cedro', 'Couro', 'Sândalo'],
    ),
    const Perfume(
      id: '4',
      name: 'Aventus',
      brand: 'Creed',
      description: 'Celebra a força, o poder e o sucesso, oferecendo notas frutadas refinadas.',
      price: 2900.00,
      imageUrl: 'https://images.unsplash.com/photo-1615634260167-c8cdede054de?q=80&w=600&auto=format&fit=crop',
      topNotes: ['Abacaxi', 'Maçã', 'Bergamota'],
      middleNotes: ['Rosa', 'Vidoeiro', 'Jasmim'],
      baseNotes: ['Musk', 'Musgo de Carvalho', 'Ambar Gris'],
    ),
    const Perfume(
      id: '5',
      name: 'Halfeti',
      brand: 'Penhaligon\'s',
      description: 'Notas ricas e robustas inspiradas nos produtos exóticos importados da Turquia.',
      price: 1950.00,
      imageUrl: 'https://images.unsplash.com/photo-1541643600914-78b084683601?q=80&w=600&auto=format&fit=crop',
      topNotes: ['Folha de Cipreste', 'Açafrão', 'Cardamomo'],
      middleNotes: ['Rosa Búlgara', 'Noz Moscada'],
      baseNotes: ['Couro', 'Oud', 'Cedro'],
    ),
    const Perfume(
      id: '6',
      name: 'Gypsy Water',
      brand: 'Byredo',
      description: 'Uma ode à beleza da cultura romani, sua vida itinerante e natureza misteriosa.',
      price: 1550.00,
      imageUrl: 'https://images.unsplash.com/photo-1557170334-a9632e77c6e4?q=80&w=600&auto=format&fit=crop',
      topNotes: ['Bergamota', 'Limão', 'Pimenta'],
      middleNotes: ['Óleo de Pinho', 'Incenso', 'Raiz de Íris'],
      baseNotes: ['Âmbar', 'Baunilha', 'Sândalo'],
    ),
  ];
});

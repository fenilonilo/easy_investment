import 'package:easy_finance/presentation/views/home/widgets/asset_carousel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'carrossel: todos em foco quando cabem; senão 1/3/5 com um no centro',
    () {
      // celular com vários: um no centro, vizinhos espiando
      final phone = carouselLayout(412, 8);
      expect(phone.fit, isFalse);
      expect(phone.visible, 1);
      expect(phone.spacing, closeTo(208, 1));
      expect(phone.peek, isTrue);

      // celular com 2: carrossel, mas sem espiar (repetiria o outro dos 2 lados)
      expect(carouselLayout(412, 2).fit, isFalse);
      expect(carouselLayout(412, 2).peek, isFalse);

      // tela grande com poucos ativos: todos lado a lado, mesmo tamanho
      for (final n in [1, 2, 3, 4, 5]) {
        final l = carouselLayout(1900, n);
        expect(l.fit, isTrue, reason: 'n=$n');
        expect(l.visible, n);
        expect(l.spacing, lessThanOrEqualTo(300));
      }

      // tela grande com muitos: 5 no carrossel, faixa centrada
      final wide20 = carouselLayout(1900, 20);
      expect(wide20.fit, isFalse);
      expect(wide20.visible, 5);
      expect(wide20.peek, isTrue);
      expect(wide20.strip, lessThanOrEqualTo(1900));

      // 6 ativos: só 1 fica de fora, então não espia
      expect(carouselLayout(1900, 6).peek, isFalse);

      // tablet
      expect(carouselLayout(800, 3).fit, isTrue);
      expect(carouselLayout(800, 20).visible, 3);
    },
  );
}

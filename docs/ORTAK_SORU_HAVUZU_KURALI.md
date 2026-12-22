# Ortak Soru Havuzu — Kesin Oyun Kuralı

Durum: Kullanıcı tarafından onaylandı. Canlıya geçiş öncesi uygulanacak geliştirme gereksinimidir.

## Temel karar

Kelime Yolu'nda oyun bölümlerine eklenmiş bütün sorular tek bir ortak soru havuzunun kaynağıdır. Şu anda kullanıcı tarafından belirtilen kapsam 1–20. bölümlerdeki tüm sorulardır. Sonradan yeni bölümlere eklenen sorular da ayrıca işlem gerektirmeden ortak havuza dahil edilmelidir.

## Kapsanan oyun modları

Aynı ortak havuz aşağıdaki modların tamamında kullanılacaktır:

- Arkadaşınla Oyna — 2 kişilik mod
- 3 kişi ile oyna
- 4 kişi ile oyna
- Turnuva

Hiçbir mod yalnızca belirli bir bölüme ait sorularla sınırlandırılmayacaktır.

## Soru seçimi

- Sorular bölüm sırasına bağlı kalmadan ortak havuzdan karışık/rastgele seçilecektir.
- Her yeni oyun/karşılaşma için soru sırası karıştırılacaktır.
- Bölüm verilerinde yapılan soru ekleme veya güncellemeler ortak havuza yansıyacaktır.
- Bölümlerdeki mevcut soru metinleri ve cevap eşleşmeleri korunacaktır; bu kural bölüm içeriklerini yeniden yazma veya silme izni vermez.

## Korunacak mevcut sistemler

- Bölüm kilitleri ve bölüm ilerleme sistemi değiştirilmeyecektir.
- Mevcut 2 kişilik arkadaş oyununun diğer kuralları korunacaktır.
- 3 ve 4 kişilik modların, turnuva sisteminin, yıldız/ödül ve oyuncu kayıtlarının mevcut kuralları bu karar nedeniyle değiştirilmemelidir.
- Soru havuzu ortaklaştırılırken oyuncu kayıtları, puanlar, yıldız bakiyeleri ve mevcut bölüm verileri silinmemeli veya sıfırlanmamalıdır.

## Canlıya geçiş öncesi kabul testleri

1. 2 kişilik modun 1–20. bölümlerdeki soru havuzundan soru alabildiği doğrulanır.
2. 3 kişilik modun aynı havuzu kullandığı doğrulanır.
3. 4 kişilik modun aynı havuzu kullandığı doğrulanır.
4. Turnuvanın aynı havuzu kullandığı doğrulanır.
5. Yeni bir bölüme soru eklendiğinde, kodda ayrı bir soru listesi güncellemesi yapmadan ortak havuza dahil olduğu doğrulanır.
6. Mevcut bölüm ilerlemesi, oyuncu kayıtları, puanlar ve yıldızlar korunarak test edilir.

## Uygulama notu

Bu belge bir ürün/teknik karar kaydıdır. Tek başına oyun kodunu değiştirmez veya canlıya dağıtım yapmaz. Uygulama, kullanıcının en güncel 20 bölümlük kaynak kodu güvenli biçimde yedeklendikten sonra tüm modların ortak soru kaynağına bağlanmasıyla tamamlanmış sayılır.

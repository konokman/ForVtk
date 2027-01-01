# ForVtk ABI policy / ForVtk ABI politikası

[English](#english) · [Türkçe](#türkçe)

## English

ForVtk has two separate binary interfaces. They follow different rules.

| Interface | Files | Compatibility |
|---|---|---|
| C DLL ABI | `forvtk.dll` and its import library | By exported symbol name and C contract |
| Fortran static ABI | `.mod` files, `forvtk_fortran` and `forvtk_pvd_collection` static libraries | Same SDK and same compiler only |

Compatibility of the DLL does not imply compatibility of the Fortran modules or static libraries.

### C DLL ABI

ForVtk DLL compatibility is based on exported symbol names and each symbol's
C ABI contract. Export ordinals are not guaranteed to remain stable between
releases. Consumers must link or resolve functions by name.

Compatibility review preserves exact symbol spelling, calling convention,
argument order and types, value versus reference passing, return behavior,
null handling, and documented ownership. Matching names alone do not prove
that complete contract. When ordinals change, record the change and identify
any known consumers that import by ordinal. Do not silently remove or rename
existing exports.

Adding exported names may shift existing ordinal values. Use name imports.
Legacy demo compatibility shims preserve DLL entry points, not removed Fortran
modules.

### Fortran static ABI

Fortran `.mod` files are compiler-specific build interfaces. DLL symbol-name
compatibility does not make module files portable between compiler families
or versions. Consumers must use the matching compiler-specific SDK modules
and libraries.

**When the SDK version changes, do a clean rebuild of all your Fortran sources
that use ForVtk modules, with the modules and libraries of that SDK.** Delete the
old object files, `.mod` files and static libraries of your project first. The
same rule applies to your own libraries that use ForVtk modules, and to
development builds with the same version number.

**Object files compiled with one SDK and static libraries from another SDK are
not supported together.** A release can add type-bound procedures to an existing
type. The source code stays compatible, but the compiled procedure table of the
type and of its extensions can change. An old object file can then call the wrong
method. The linker gives no error. The program can crash or **return wrong
results without a message**.

This was observed with GNU Fortran and with Intel ifx:

- GNU Fortran: calls through `class(...)` in the old object file failed.
- Intel ifx: calls made inside the new library on an object from the old object
  file failed.

Tests that pass for some calls do not make such a mix safe.

### What has been tested

These results are for Windows x64, Release, with Intel ifx 2026.0 and
GNU Fortran 16.2. The first three rows compare releases. The other rows compare
two successive development versions after v0.1.10-beta.

| Combination | Result |
|---|---|
| v0.1.12-beta programs, only the ForVtk DLL replaced by the one of v0.1.13-beta | 43 programs with each compiler, 91 of 91 tests passed |
| v0.1.11-beta programs, only the ForVtk DLL replaced by the one of v0.1.12-beta | 37 programs with each compiler, 62 of 62 tests passed |
| v0.1.10-beta programs, only the ForVtk DLL replaced by the one of v0.1.11-beta | 27 programs with each compiler, 39 of 39 tests passed |
| Existing program, only `forvtk.dll` replaced by the newer one | The tested programs passed |
| Sources rebuilt with the new modules and libraries | Passed |
| Old object files with the new static library | **Failed with both compilers. Not supported** |

These combinations have not been tested. Do not treat them as supported:

- a newer program with an older `forvtk.dll`
- replacing only the DLL across version pairs that are not in the table
- modules or static libraries with another compiler version
- mixed Debug and Release files
- other operating systems

### Basis

FBS-1.0 draft.2, section 4, requires exact `bind(C, name=...)` correspondence
with the external symbol. This policy adds no promise of stable ordinals.
Visual Studio export verification compares names. Code::Blocks generates
its GNU import library from the exported names without an ordinal `NONAME`
directive.

## Türkçe

ForVtk'nın iki ayrı ikili arayüzü vardır. Kuralları farklıdır.

| Arayüz | Dosyalar | Uyumluluk |
|---|---|---|
| C DLL ABI | `forvtk.dll` ve import kitaplığı | Dışa aktarılan sembol adına ve C sözleşmesine göre |
| Fortran statik ABI | `.mod` dosyaları, `forvtk_fortran` ve `forvtk_pvd_collection` statik kitaplıkları | Yalnız aynı SDK ve aynı derleyici |

DLL'in uyumlu olması, Fortran modüllerinin veya statik kitaplıkların da uyumlu olduğu anlamına gelmez.

### C DLL ABI

ForVtk DLL uyumluluğu, dışa aktarılan sembol adlarına ve her sembolün C ABI
sözleşmesine dayanır. Sıra numaralarının (ordinal) sürümler arasında aynı
kalacağı garanti edilmez. Kullanıcılar işlevlere adıyla bağlanmalıdır.

Uyumluluk incelemesi şunları korur: sembolün tam yazımı, çağrı kuralı, argüman
sırası ve türleri, değerle veya başvuruyla aktarım, dönüş davranışı, boş işaretçi
davranışı ve belgelenmiş sahiplik. Adların aynı olması bu sözleşmenin tamamını
kanıtlamaz. Sıra numaraları değişirse değişiklik kaydedilir ve sıra numarasıyla
bağlandığı bilinen kullanıcılar belirtilir. Var olan semboller sessizce silinmez
ve yeniden adlandırılmaz.

Yeni ad eklemek var olan sıra numaralarını kaydırabilir. Adla bağlanın. Eski demo
uyumluluk işlevleri DLL giriş noktalarını korur, kaldırılmış Fortran modüllerini
korumaz.

### Fortran statik ABI

Fortran `.mod` dosyaları derleyiciye özgü derleme arayüzleridir. DLL sembol
adlarının uyumlu olması, modül dosyalarını derleyici aileleri veya sürümleri
arasında taşınabilir yapmaz. Kullanıcılar, derleyicilerine uygun SDK'nın
modüllerini ve kitaplıklarını birlikte kullanmalıdır.

**SDK sürümü değiştiğinde, ForVtk modüllerini kullanan tüm Fortran kaynaklarınızı
o SDK'nın modülleri ve kitaplıklarıyla temiz olarak yeniden derleyin.** Önce
projenizdeki eski nesne dosyalarını, `.mod` dosyalarını ve statik kitaplıkları
silin. Aynı kural, ForVtk modüllerini kullanan kendi kitaplıklarınız ve aynı sürüm
numarasını taşıyan geliştirme derlemeleri için de geçerlidir.

**Bir SDK ile derlenmiş nesne dosyalarının başka bir SDK'nın statik kitaplıklarıyla
birlikte kullanılması desteklenmez.** Bir sürüm, var olan bir türe yeni yöntem
ekleyebilir. Kaynak kod uyumlu kalır, ancak türün ve ondan türeyen türlerin
derlenmiş yöntem tablosu değişebilir. Eski nesne dosyası bu durumda yanlış metodu
çağırabilir. Bağlayıcı hata vermez. Program çökebilir veya **hiçbir uyarı vermeden
yanlış sonuç üretebilir**.

Bu durum GNU Fortran ve Intel ifx ile gözlendi:

- GNU Fortran: eski nesne dosyasındaki `class(...)` üzerinden yapılan çağrılar bozuldu.
- Intel ifx: yeni kitaplığın, eski nesne dosyasından gelen nesne üzerinde kendi
  içinden yaptığı çağrılar bozuldu.

Bazı çağrıların testten geçmesi bu karışımı güvenli yapmaz.

### Sınanan durumlar

Bu sonuçlar Windows x64, Release, Intel ifx 2026.0 ve GNU Fortran 16.2 içindir.
İlk üç satır sürümleri karşılaştırır. Diğer satırlar v0.1.10-beta
sonrasındaki art arda iki geliştirme sürümü içindir.

| Birleşim | Sonuç |
|---|---|
| v0.1.12-beta programları, yalnız ForVtk DLL'i v0.1.13-beta sürümündekiyle değiştirildi | Her derleyicide 43 program, 91 testin tümü geçti |
| v0.1.11-beta programları, yalnız ForVtk DLL'i v0.1.12-beta sürümündekiyle değiştirildi | Her derleyicide 37 program, 62 testin 62'si geçti |
| v0.1.10-beta programları, yalnız ForVtk DLL'i v0.1.11-beta sürümündekiyle değiştirildi | Her derleyicide 27 program, 39 testin 39'u geçti |
| Var olan program, yalnız `forvtk.dll` yenisiyle değiştirildi | Sınanan programlar geçti |
| Kaynaklar yeni modüller ve kitaplıklarla yeniden derlendi | Geçti |
| Eski nesne dosyaları ile yeni statik kitaplık | **İki derleyicide de başarısız. Desteklenmez** |

Şu birleşimler sınanmadı. Destekleniyor kabul etmeyin:

- yeni program ile eski `forvtk.dll`
- tabloda olmayan sürüm çiftleri arasında yalnız DLL'in değiştirilmesi
- başka bir derleyici sürümüyle modül veya statik kitaplık kullanımı
- Debug ve Release dosyalarının karıştırılması
- diğer işletim sistemleri

### Dayanak

FBS-1.0 draft.2, 4. bölüm, `bind(C, name=...)` adının dış sembolle tam olarak
eşleşmesini ister. Bu politika sabit sıra numarası sözü vermez. Visual Studio
export denetimi adları karşılaştırır. Code::Blocks, GNU import kitaplığını dışa
aktarılan adlardan üretir ve sıra numarasına bağlayan `NONAME` yönergesini
kullanmaz.

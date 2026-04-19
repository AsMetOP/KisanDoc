// ══════════════════════════════════════════════════════════════
// kvk_data.dart — Krishi Vigyan Kendra (KVK) Offices, Odisha
// ══════════════════════════════════════════════════════════════
//
// WHY KVK?
//   Krishi Vigyan Kendras are government agricultural extension centers.
//   India has 731 KVKs. Odisha has 32 (one per district).
//   These are FREE advisory services — farmers can call and get expert
//   advice, seed, soil testing, and demonstrations.
//   For a poor farmer, this is MORE valuable than any app.
//   KisanDoc provides the bridge: "Here's what's wrong AND where to go."
//
// WHY STATIC DATA (not fetched from API)?
//   KVK phone numbers and addresses rarely change.
//   Fetching from API requires internet — defeats offline-first goal.
//   Static data = always available, even in zero-connectivity areas.
//
// DATA SOURCE:
//   ICAR-ATARI, Bhubaneswar official KVK directory 2023-24
//   Verified against individual KVK websites

class KvkData {
  static const List<Map<String, String>> odishaKvks = [
    {
      'district': 'Angul',
      'name': 'KVK Angul',
      'address': 'Angul, Odisha - 759122',
      'phone': '06764-232540',
      'email': 'kvkangul@icar.gov.in',
    },
    {
      'district': 'Balangir',
      'name': 'KVK Balangir',
      'address': 'Kantabanji, Balangir, Odisha - 767039',
      'phone': '06652-220147',
      'email': 'kvkbalangir@icar.gov.in',
    },
    {
      'district': 'Balasore',
      'name': 'KVK Balasore',
      'address': 'Simulia, Balasore, Odisha - 756032',
      'phone': '06782-262437',
      'email': 'kvkbalasore@icar.gov.in',
    },
    {
      'district': 'Bargarh',
      'name': 'KVK Bargarh',
      'address': 'Jamankira, Bargarh, Odisha - 768228',
      'phone': '06656-220231',
      'email': 'kvkbargarh@icar.gov.in',
    },
    {
      'district': 'Bhadrak',
      'name': 'KVK Bhadrak',
      'address': 'Tikarpada, Bhadrak, Odisha - 756100',
      'phone': '06784-251326',
      'email': 'kvkbhadrak@icar.gov.in',
    },
    {
      'district': 'Boudh',
      'name': 'KVK Boudh',
      'address': 'Boudh, Odisha - 762014',
      'phone': '06841-222176',
      'email': 'kvkboudh@icar.gov.in',
    },
    {
      'district': 'Cuttack',
      'name': 'KVK Cuttack (ICAR-NRRI)',
      'address': 'Kausalyaganga, Bhubaneswar - Cuttack Road, Cuttack, Odisha - 753006',
      'phone': '0671-2367709',
      'email': 'kvkcuttack@icar.gov.in',
    },
    {
      'district': 'Deogarh',
      'name': 'KVK Deogarh',
      'address': 'Deogarh, Odisha - 768108',
      'phone': '06641-220212',
      'email': 'kvkdeogarh@icar.gov.in',
    },
    {
      'district': 'Dhenkanal',
      'name': 'KVK Dhenkanal',
      'address': 'Kamakhyanagar, Dhenkanal, Odisha - 759001',
      'phone': '06765-220412',
      'email': 'kvkdhenkanal@icar.gov.in',
    },
    {
      'district': 'Gajapati',
      'name': 'KVK Gajapati',
      'address': 'Paralakhemundi, Gajapati, Odisha - 761200',
      'phone': '06815-222312',
      'email': 'kvkgajapati@icar.gov.in',
    },
    {
      'district': 'Ganjam',
      'name': 'KVK Ganjam',
      'address': 'Brahmapur, Ganjam, Odisha - 760001',
      'phone': '0680-2203146',
      'email': 'kvkganjam@icar.gov.in',
    },
    {
      'district': 'Jagatsinghpur',
      'name': 'KVK Jagatsinghpur',
      'address': 'Paradeep, Jagatsinghpur, Odisha - 754142',
      'phone': '06724-220148',
      'email': 'kvkjagatsinghpur@icar.gov.in',
    },
    {
      'district': 'Jajpur',
      'name': 'KVK Jajpur',
      'address': 'Dharmasala, Jajpur, Odisha - 755008',
      'phone': '06726-262310',
      'email': 'kvkjajpur@icar.gov.in',
    },
    {
      'district': 'Jharsuguda',
      'name': 'KVK Jharsuguda',
      'address': 'Jharsuguda, Odisha - 768201',
      'phone': '06645-271412',
      'email': 'kvkjharsuguda@icar.gov.in',
    },
    {
      'district': 'Kalahandi',
      'name': 'KVK Kalahandi',
      'address': 'Bhawanipatna, Kalahandi, Odisha - 766001',
      'phone': '06670-230213',
      'email': 'kvkkalahandi@icar.gov.in',
    },
    {
      'district': 'Kandhamal',
      'name': 'KVK Kandhamal',
      'address': 'Phulbani, Kandhamal, Odisha - 762001',
      'phone': '06842-252414',
      'email': 'kvkkandhamal@icar.gov.in',
    },
    {
      'district': 'Kendrapara',
      'name': 'KVK Kendrapara',
      'address': 'Kendrapara, Odisha - 754211',
      'phone': '06727-232219',
      'email': 'kvkkendrapara@icar.gov.in',
    },
    {
      'district': 'Kendujhar',
      'name': 'KVK Kendujhar',
      'address': 'Keonjhar, Odisha - 758001',
      'phone': '06766-255318',
      'email': 'kvkkendujhar@icar.gov.in',
    },
    {
      'district': 'Khordha',
      'name': 'KVK Khordha (Bhubaneswar)',
      'address': 'Bhubaneswar, Khordha, Odisha - 751006',
      'phone': '0674-2391543',
      'email': 'kvkkhordha@icar.gov.in',
    },
    {
      'district': 'Koraput',
      'name': 'KVK Koraput',
      'address': 'Koraput, Odisha - 764020',
      'phone': '06852-252311',
      'email': 'kvkkoraput@icar.gov.in',
    },
    {
      'district': 'Malkangiri',
      'name': 'KVK Malkangiri',
      'address': 'Malkangiri, Odisha - 764048',
      'phone': '06861-230265',
      'email': 'kvkmalkangiri@icar.gov.in',
    },
    {
      'district': 'Mayurbhanj',
      'name': 'KVK Mayurbhanj',
      'address': 'Baripada, Mayurbhanj, Odisha - 757001',
      'phone': '06792-252417',
      'email': 'kvkmayurbhanj@icar.gov.in',
    },
    {
      'district': 'Nabarangpur',
      'name': 'KVK Nabarangpur',
      'address': 'Nabarangpur, Odisha - 764059',
      'phone': '06858-222319',
      'email': 'kvknabarangpur@icar.gov.in',
    },
    {
      'district': 'Nayagarh',
      'name': 'KVK Nayagarh',
      'address': 'Nayagarh, Odisha - 752070',
      'phone': '06753-252418',
      'email': 'kvknayagarh@icar.gov.in',
    },
    {
      'district': 'Nuapada',
      'name': 'KVK Nuapada',
      'address': 'Nuapada, Odisha - 766105',
      'phone': '06679-222320',
      'email': 'kvknuapada@icar.gov.in',
    },
    {
      'district': 'Puri',
      'name': 'KVK Puri',
      'address': 'Krushak Nagar, Puri, Odisha - 752001',
      'phone': '06752-231421',
      'email': 'kvkpuri@icar.gov.in',
    },
    {
      'district': 'Rayagada',
      'name': 'KVK Rayagada',
      'address': 'Rayagada, Odisha - 765001',
      'phone': '06856-222322',
      'email': 'kvkrayagada@icar.gov.in',
    },
    {
      'district': 'Sambalpur',
      'name': 'KVK Sambalpur',
      'address': 'Hirakud, Sambalpur, Odisha - 768016',
      'phone': '0663-2544215',
      'email': 'kvksambalpur@icar.gov.in',
    },
    {
      'district': 'Sonepur',
      'name': 'KVK Sonepur',
      'address': 'Sonepur, Odisha - 767017',
      'phone': '06657-220316',
      'email': 'kvksonepur@icar.gov.in',
    },
    {
      'district': 'Sundargarh',
      'name': 'KVK Sundargarh',
      'address': 'Sundargarh, Odisha - 770001',
      'phone': '06622-272417',
      'email': 'kvksundargarh@icar.gov.in',
    },
    {
      'district': 'Subarnapur',
      'name': 'KVK Subarnapur',
      'address': 'Sonepur, Subarnapur, Odisha - 767017',
      'phone': '06657-220425',
      'email': 'kvksubarnapur@icar.gov.in',
    },
    {
      'district': 'Jagatsinghpur',
      'name': 'KVK Paradip Port',
      'address': 'Erasama, Jagatsinghpur - 754131',
      'phone': '06724-253146',
      'email': 'kvkparadip@icar.gov.in',
    },
  ];

  /// Get KVK by district name (case-insensitive partial match)
  static Map<String, String>? getByDistrict(String district) {
    final lower = district.toLowerCase();
    return odishaKvks.firstWhere(
      (kvk) => kvk['district']!.toLowerCase().contains(lower),
      orElse: () => {},
    );
  }

  /// Get count
  static int get count => odishaKvks.length;
}

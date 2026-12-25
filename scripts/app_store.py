"""App Store release of Hagzz. The output is public: no contact details.

  prepare <build>  fill in the draft version: texts, pictures, review login, build
  submit  <build>  check the draft and the reviewer's login, then send it to Apple
"""
import hashlib, json, os, pathlib, sys, time, urllib.error, urllib.request

BUNDLE, VERSION = 'com.unlimited.hagzz', '15.2'
SITE, API = 'https://hagzz.el7lm.com/', 'https://api.hagzz.el7lm.com/api/'
REVIEW_PHONE, REVIEW_CODE = '1070809633', '12345'
NOTES = f"""Hagzz books sports courts and trainings that take place in person, in Egypt and Qatar. Payments are for these real-world services.

Signing in (the code normally arrives on WhatsApp; this number has a fixed code and no message is sent):
1. Account tab > Sign in.
2. Country code +20 (Egypt), number {REVIEW_PHONE}, then Send Code.
3. Enter the code {REVIEW_CODE}.
Sign in with Apple also works; the first time it asks to confirm a phone number, so please use the number above.

Browsing works without an account. The language can be switched to English at the top of the sign-in screen.
Deleting the account: Account tab > Delete Account."""
NEWS = {
    'en-US': "A completely new design.\n• Book a court by the hour, or join a training with a coach.\n• Sign in with Apple, or with a code on WhatsApp.\n• Pay safely in your country's currency in Egypt and Qatar.\n• Switch between Arabic and English before signing in.\n• Fixes for connection and sign-in problems.",
    'ar-SA': "تصميم جديد بالكامل.\n• احجز ملعبًا بالساعة أو انضم إلى تدريب مع مدرب.\n• سجّل الدخول بحساب Apple أو برمز على واتساب.\n• ادفع بأمان بعملة بلدك في مصر وقطر.\n• بدّل بين العربية والإنجليزية قبل تسجيل الدخول.\n• إصلاح مشكلات الاتصال وتسجيل الدخول.",
}
# Partners' banners are advertising; trainings include fitness and nutrition. There is no chat, public user content or social feed.
AGE = {'advertising': True, 'healthOrWellnessTopics': True, 'gunsOrOtherWeapons': 'NONE', 'datingAndRelationships': 'NONE',
       'lootBox': False, 'messagingAndChat': False, 'parentalControls': False, 'ageAssurance': False, 'sharedLocation': False,
       'socialMedia': False, 'userGeneratedContent': False}


def token():
    import jwt
    return jwt.encode({'iss': os.environ['ASC_ISSUER_ID'], 'exp': int(time.time()) + 600, 'aud': 'appstoreconnect-v1'},
                      os.environ['ASC_KEY_P8'], algorithm='ES256', headers={'kid': os.environ['ASC_KEY_ID']})


def call(method, path, body=None):
    request = urllib.request.Request('https://api.appstoreconnect.apple.com/v1/' + path, method=method,
                                     data=json.dumps(body).encode() if body else None,
                                     headers={'Authorization': 'Bearer ' + token(), 'Content-Type': 'application/json'})
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            text = response.read()
            return json.loads(text) if text else None
    except urllib.error.HTTPError as error:
        problems = json.load(error).get('errors', [])
        for p in problems:
            print('  APPLE', method, path.split('?')[0], '|', p.get('code'), '|', p.get('detail'))
            for where, more in ((p.get('meta') or {}).get('associatedErrors') or {}).items():
                for m in more:
                    print('    ', where, '|', m.get('code'), '|', m.get('detail'))
        raise


def get(path):
    return call('GET', path)['data']


def patch(kind, id, attributes=None, relationships=None):
    data = {'type': kind, 'id': id}
    if attributes: data['attributes'] = attributes
    if relationships: data['relationships'] = relationships
    return call('PATCH', f'{kind}/{id}', {'data': data})


def post(kind, attributes, **links):
    related = {name: {'data': {'type': type, 'id': id}} for name, (type, id) in links.items()}
    return call('POST', kind, {'data': {'type': kind, 'attributes': attributes, 'relationships': related}})['data']


def draft(app):
    versions = get(f'apps/{app}/appStoreVersions?filter[platform]=IOS&limit=20')
    return next((v for v in versions if v['attributes']['versionString'] == VERSION), None)


def find_build(app, number):
    found = get(f'builds?filter[app]={app}&filter[version]={number}&filter[preReleaseVersion.version]={VERSION}')
    if not found or found[0]['attributes']['processingState'] != 'VALID':
        sys.exit(f'Build {number} is not ready at Apple yet')
    return found[0]['id']


def pictures(localization, folder):
    files = sorted(folder.glob('*.png'))
    sets = get(f'appStoreVersionLocalizations/{localization}/appScreenshotSets')
    for old in sets:  # the pictures of the old design; earlier versions keep theirs
        call('DELETE', f"appScreenshotSets/{old['id']}")
    target = post('appScreenshotSets', {'screenshotDisplayType': 'APP_IPHONE_67'},
                  appStoreVersionLocalization=('appStoreVersionLocalizations', localization))['id']
    for file in files:
        data = file.read_bytes()
        shot = post('appScreenshots', {'fileName': file.name, 'fileSize': len(data)}, appScreenshotSet=('appScreenshotSets', target))
        for part in shot['attributes']['uploadOperations']:
            urllib.request.urlopen(urllib.request.Request(
                part['url'], method=part['method'], data=data[part['offset']:part['offset'] + part['length']],
                headers={h['name']: h['value'] for h in part['requestHeaders']}), timeout=120).read()
        patch('appScreenshots', shot['id'], {'uploaded': True, 'sourceFileChecksum': hashlib.md5(data).hexdigest()})
    for _ in range(30):
        states = [s['attributes']['assetDeliveryState']['state'] for s in get(f'appScreenshotSets/{target}/appScreenshots')]
        if all(s == 'COMPLETE' for s in states): break
        if 'FAILED' in states: sys.exit('Apple refused a picture')
        time.sleep(5)
    print('  pictures', folder.name, states)


def prepare(app, number):
    build = find_build(app, number)
    version = draft(app)
    if not version:
        version = post('appStoreVersions', {'platform': 'IOS', 'versionString': VERSION}, app=('apps', app))
        print('created draft', VERSION)
    id = version['id']
    patch('appStoreVersions', id, {'copyright': '2026 Hagzz', 'releaseType': 'AFTER_APPROVAL'},
          {'build': {'data': {'type': 'builds', 'id': build}}})
    for text in get(f'appStoreVersions/{id}/appStoreVersionLocalizations'):
        locale = text['attributes']['locale']
        patch('appStoreVersionLocalizations', text['id'], {'whatsNew': NEWS[locale], 'supportUrl': SITE})
        pictures(text['id'], pathlib.Path('store/screenshots') / locale)
    login = {'demoAccountRequired': True, 'demoAccountName': '+20 ' + REVIEW_PHONE, 'demoAccountPassword': REVIEW_CODE, 'notes': NOTES}
    review = get(f'appStoreVersions/{id}/appStoreReviewDetail')
    if review:
        patch('appStoreReviewDetails', review['id'], login)
    else:
        post('appStoreReviewDetails', login, appStoreVersion=('appStoreVersions', id))
    for info in get(f'apps/{app}/appInfos'):
        if (info['attributes'].get('state') or info['attributes'].get('appStoreState')) == 'READY_FOR_DISTRIBUTION': continue
        for text in get(f"appInfos/{info['id']}/appInfoLocalizations"):
            patch('appInfoLocalizations', text['id'], {'privacyPolicyUrl': SITE + 'privacy.html'})
        age = get(f"appInfos/{info['id']}/ageRatingDeclaration")
        print('  age answers before:', age['attributes'])
        for name, value in AGE.items():
            if age['attributes'].get(name, 0) is not None: continue
            for answer in ([value, False] if value == 'NONE' else [value]):
                try:
                    patch('ageRatingDeclarations', age['id'], {name: answer}); break
                except urllib.error.HTTPError: pass
        print('  age answers after:', get(f"appInfos/{info['id']}/ageRatingDeclaration")['attributes'])
    show(app)


def show(app):
    version = draft(app); id = version['id']; a = version['attributes']
    print('DRAFT', a['versionString'], a.get('appVersionState'), '| release', a['releaseType'], '| build', get(f'appStoreVersions/{id}/build')['attributes']['version'])
    for text in get(f'appStoreVersions/{id}/appStoreVersionLocalizations'):
        t = text['attributes']
        shots = {s['attributes']['screenshotDisplayType']: len(get(f"appScreenshotSets/{s['id']}/appScreenshots")) for s in get(f"appStoreVersionLocalizations/{text['id']}/appScreenshotSets")}
        print('  ', t['locale'], t['supportUrl'], '| description', bool(t['description']), '| news', bool(t['whatsNew']), '| pictures', shots)
    review = get(f'appStoreVersions/{id}/appStoreReviewDetail')['attributes']
    print('   review:', {k: bool(review.get(k)) for k in ('contactFirstName', 'contactLastName', 'contactPhone', 'contactEmail', 'demoAccountName', 'demoAccountPassword', 'notes')})
    for info in get(f'apps/{app}/appInfos'):
        print('   page', info['attributes'].get('state'), info['attributes'].get('appStoreAgeRating'), [t['attributes']['privacyPolicyUrl'] for t in get(f"appInfos/{info['id']}/appInfoLocalizations")])


def check_login():
    def ask(path, **fields):
        request = urllib.request.Request(API + path, data=json.dumps(fields).encode(), headers={'Content-Type': 'application/json', 'Accept': 'application/json'})
        return json.load(urllib.request.urlopen(request, timeout=30))
    ask('login', phone=REVIEW_PHONE, country_code='+20', lang='en')
    if ask('verify-otp', phone_number=REVIEW_PHONE, country_code='+20', otp=REVIEW_CODE).get('status') != 200:
        sys.exit("The reviewer's login does not work")
    for page in (SITE, SITE + 'privacy.html'):
        urllib.request.urlopen(page, timeout=30)
    print('the reviewer can sign in, and the support and privacy pages open')


def submit(app, number):
    check_login()
    version = draft(app)
    if get(f"appStoreVersions/{version['id']}/build")['id'] != find_build(app, number):
        sys.exit('The draft holds another build')
    open_ones = [s for s in get(f'reviewSubmissions?filter[app]={app}&filter[platform]=IOS&filter[state]=READY_FOR_REVIEW')]
    review = open_ones[0] if open_ones else post('reviewSubmissions', {'platform': 'IOS'}, app=('apps', app))
    if not get(f"reviewSubmissions/{review['id']}/items"):
        post('reviewSubmissionItems', {}, reviewSubmission=('reviewSubmissions', review['id']), appStoreVersion=('appStoreVersions', version['id']))
    print('SUBMITTED', patch('reviewSubmissions', review['id'], {'submitted': True})['data']['attributes']['state'])
    show(app)


if __name__ == '__main__':
    task, number = sys.argv[1], sys.argv[2]
    app = get(f'apps?filter[bundleId]={BUNDLE}')[0]['id']
    {'prepare': prepare, 'submit': submit}[task](app, number)

#import "SettingsViewController.h"

@interface HatiktokRegionController : UITableViewController
@property (nonatomic, strong) NSArray<NSDictionary *> *regions;
@end

@implementation HatiktokRegionController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Région / Pays";
    self.tableView.backgroundColor = [UIColor blackColor];
    self.tableView.separatorColor = [UIColor colorWithWhite:0.18 alpha:1.0];
    self.regions = @[
        @{@"area": @"Tchad 🇹🇩", @"code": @"TD", @"mcc": @"622", @"mnc": @"01"},
        @{@"area": @"France 🇫🇷", @"code": @"FR", @"mcc": @"208", @"mnc": @"10"},
        @{@"area": @"United States 🇺🇸", @"code": @"US", @"mcc": @"310", @"mnc": @"00"},
        @{@"area": @"United Kingdom 🇬🇧", @"code": @"GB", @"mcc": @"234", @"mnc": @"30"},
        @{@"area": @"Saudi Arabia 🇸🇦", @"code": @"SA", @"mcc": @"420", @"mnc": @"01"},
        @{@"area": @"United Arab Emirates 🇦🇪", @"code": @"AE", @"mcc": @"424", @"mnc": @"02"},
        @{@"area": @"Algeria 🇩🇿", @"code": @"DZ", @"mcc": @"603", @"mnc": @"01"},
        @{@"area": @"Egypt 🇪🇬", @"code": @"EG", @"mcc": @"602", @"mnc": @"01"},
        @{@"area": @"Sudan 🇸🇩", @"code": @"SD", @"mcc": @"634", @"mnc": @"01"},
        @{@"area": @"Canada 🇨🇦", @"code": @"CA", @"mcc": @"302", @"mnc": @"720"},
        @{@"area": @"Germany 🇩🇪", @"code": @"DE", @"mcc": @"262", @"mnc": @"01"},
        @{@"area": @"Japan 🇯🇵", @"code": @"JP", @"mcc": @"440", @"mnc": @"00"},
        @{@"area": @"South Korea 🇰🇷", @"code": @"KR", @"mcc": @"450", @"mnc": @"05"},
        @{@"area": @"Brazil 🇧🇷", @"code": @"BR", @"mcc": @"724", @"mnc": @"06"},
        @{@"area": @"Turkey 🇹🇷", @"code": @"TR", @"mcc": @"286", @"mnc": @"01"}
    ];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.regions.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"RegionCell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"RegionCell"];
    }
    NSDictionary *item = self.regions[indexPath.row];
    cell.textLabel.text = item[@"area"];
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
    cell.tintColor = [UIColor systemPinkColor];
    
    NSDictionary *saved = [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"region"];
    cell.accessoryType = [saved[@"code"] isEqualToString:item[@"code"]] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    [[NSUserDefaults standardUserDefaults] setObject:self.regions[indexPath.row] forKey:@"region"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [tableView reloadData];
}

@end
@interface SettingsViewController ()
@property (nonatomic, strong) NSArray<NSDictionary *> *sections;
@end

@implementation SettingsViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Hatiktok";
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.tableView.backgroundColor = [UIColor blackColor];
    self.tableView.separatorColor = [UIColor colorWithWhite:0.18 alpha:1.0];

    UIBarButtonItem *closeBtn = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(closeMenu)];
    closeBtn.tintColor = [UIColor systemPinkColor];
    self.navigationItem.rightBarButtonItem = closeBtn;

    self.sections = @[
        @{
            @"header": @"Flux (Feed)",
            @"items": @[
                @{@"title": @"Supprimer les pubs", @"sub": @"Bloquer toutes les publicités TikTok", @"key": @"hide_ads", @"def": @YES, @"icon": @"nosign", @"color": [UIColor systemRedColor], @"type": @"switch"},
                @{@"title": @"Télécharger les vidéos", @"sub": @"Appui long pour enregistrer sans filigrane", @"key": @"dw_videos", @"def": @YES, @"icon": @"arrow.down.circle.fill", @"color": [UIColor systemBlueColor], @"type": @"switch"},
                @{@"title": @"Télécharger les musiques", @"sub": @"Appui long pour extraire l'audio", @"key": @"dw_musics", @"def": @YES, @"icon": @"music.note", @"color": [UIColor systemPurpleColor], @"type": @"switch"},
                @{@"title": @"Bouton masquer l'interface", @"sub": @"Afficher un bouton pour cacher les icônes", @"key": @"remove_elements_button", @"def": @YES, @"icon": @"eye.slash.fill", @"color": [UIColor systemTealColor], @"type": @"switch"},
                @{@"title": @"Copier la description", @"sub": @"Copier le texte de la vidéo par appui long", @"key": @"copy_decription", @"def": @YES, @"icon": @"doc.on.doc.fill", @"color": [UIColor systemOrangeColor], @"type": @"switch"},
                @{@"title": @"Copier le lien vidéo", @"sub": @"Copier l'URL directe de la vidéo", @"key": @"copy_video_link", @"def": @YES, @"icon": @"link", @"color": [UIColor systemIndigoColor], @"type": @"switch"},
                @{@"title": @"Copier le lien musique", @"sub": @"Copier l'URL directe du son", @"key": @"copy_music_link", @"def": @YES, @"icon": @"music.note.list", @"color": [UIColor systemPinkColor], @"type": @"switch"},
                @{@"title": @"Lecture automatique", @"sub": @"Passer à la vidéo suivante automatiquement", @"key": @"auto_play", @"def": @NO, @"icon": @"play.fill", @"color": [UIColor systemGreenColor], @"type": @"switch"},
                @{@"title": @"Barre de progression", @"sub": @"Afficher la barre de temps en bas", @"key": @"show_porgress_bar", @"def": @YES, @"icon": @"slider.horizontal.3", @"color": [UIColor systemYellowColor], @"type": @"switch"}
            ]
        },
        @{
            @"header": @"Profil",
            @"items": @[
                @{@"title": @"Sauvegarder photo de profil", @"sub": @"Appui long sur l'avatar", @"key": @"save_profile", @"def": @YES, @"icon": @"person.crop.circle.fill", @"color": [UIColor systemCyanColor], @"type": @"switch"},
                @{@"title": @"Copier infos du profil", @"sub": @"Copier la bio et le pseudo par appui long", @"key": @"copy_profile_information", @"def": @YES, @"icon": @"info.circle.fill", @"color": [UIColor systemBlueColor], @"type": @"switch"},
                              @{@"title": @"Étendre les commentaires", @"sub": @"Jusqu'à 240 caractères", @"key": @"extended_comment", @"def": @YES, @"icon": @"bubble.left.fill", @"color": [UIColor systemGreenColor], @"type": @"switch"}
            ]
        },
        @{
            @"header": @"Confirmations",
            @"items": @[
                @{@"title": @"Confirmer les J'aime", @"sub": @"Demander avant d'aimer une vidéo", @"key": @"like_confirm", @"def": @NO, @"icon": @"heart.fill", @"color": [UIColor systemPinkColor], @"type": @"switch"},
                @{@"title": @"Confirmer J'aime commentaire", @"sub": @"Demander avant d'aimer un commentaire", @"key": @"like_comment_confirm", @"def": @NO, @"icon": @"hand.thumbsup.fill", @"color": [UIColor systemOrangeColor], @"type": @"switch"},
                @{@"title": @"Confirmer Je n'aime pas", @"sub": @"Demander avant de disliker un commentaire", @"key": @"dislike_comment_confirm", @"def": @NO, @"icon": @"hand.thumbsdown.fill", @"color": [UIColor systemRedColor], @"type": @"switch"},
                @{@"title": @"Confirmer l'abonnement", @"sub": @"Demander avant de suivre un compte", @"key": @"follow_confirm", @"def": @NO, @"icon": @"person.badge.plus.fill", @"color": [UIColor systemIndigoColor], @"type": @"switch"}
            ]
        },
        @{
            @"header": @"Pays & Région",
            @"items": @[
                @{@"title": @"Activer le changement de région", @"sub": @"Simuler un autre pays", @"key": @"en_region", @"def": @NO, @"icon": @"globe", @"color": [UIColor systemBlueColor], @"type": @"switch"},
                @{@"title": @"Choisir le pays", @"sub": @"Sélectionner la région simulée", @"key": @"region_picker", @"def": @NO, @"icon": @"flag.fill", @"color": [UIColor systemGreenColor], @"type": @"region"}
            ]
        },
        @{
            @"header": @"Options Fake & Sécurité",
            @"items": @[
                @{@"title": @"Badge vérifié bleu (local)", @"sub": @"Afficher le badge sur votre profil", @"key": @"fake_verify", @"def": @NO, @"icon": @"checkmark.seal.fill", @"color": [UIColor systemBlueColor], @"type": @"switch"},
                @{@"title": @"Activer compteurs Fake", @"sub": @"Modifier abonnés / abonnements", @"key": @"en_fake", @"def": @NO, @"icon": @"number.circle.fill", @"color": [UIColor systemPurpleColor], @"type": @"switch"},
                @{@"title": @"Nombre d'abonnés (Followers)", @"sub": @"Appuyer pour définir", @"key": @"follower_count", @"def": @"", @"icon": @"person.2.fill", @"color": [UIColor systemTealColor], @"type": @"text"},
                @{@"title": @"Nombre d'abonnements (Following)", @"sub": @"Appuyer pour définir", @"key": @"following_count", @"def": @"", @"icon": @"person.fill.checkmark", @"color": [UIColor systemCyanColor], @"type": @"text"},
                @{@"title": @"Verrouillage (Padlock)", @"sub": @"Protéger TikTok avec FaceID / Code", @"key": @"padlock", @"def": @NO, @"icon": @"lock.fill", @"color": [UIColor systemYellowColor], @"type": @"switch"}
            ]
        }
    ];

}

- (void)closeMenu {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.sections.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.sections[section][@"header"];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [self.sections[section][@"items"] count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"HatiktokCell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"HatiktokCell"];
    }
    NSDictionary *item = self.sections[indexPath.section][@"items"][indexPath.row];
    cell.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
    cell.textLabel.text = item[@"title"];
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.detailTextLabel.text = item[@"sub"];
    cell.detailTextLabel.textColor = [UIColor lightGrayColor];
    cell.detailTextLabel.numberOfLines = 0;

    UIView *iconBg = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 30, 30)];
    iconBg.backgroundColor = item[@"color"];
    iconBg.layer.cornerRadius = 7;
    UIImageView *iconView = [[UIImageView alloc] initWithFrame:CGRectMake(5, 5, 20, 20)];
    iconView.image = [UIImage systemImageNamed:item[@"icon"]];
    iconView.tintColor = [UIColor whiteColor];
    iconView.contentMode = UIViewContentModeScaleAspectFit;
    [iconBg addSubview:iconView];

    UIGraphicsBeginImageContextWithOptions(iconBg.bounds.size, NO, 0.0);
    [iconBg.layer renderInContext:UIGraphicsGetCurrentContext()];
    cell.imageView.image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    UISwitch *sw = [[UISwitch alloc] init];
    sw.onTintColor = [UIColor systemPinkColor];
    id val = [[NSUserDefaults standardUserDefaults] objectForKey:item[@"key"]];
    sw.on = val ? [val boolValue] : [item[@"def"] boolValue];
    sw.tag = (indexPath.section * 100) + indexPath.row;
    [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = sw;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

- (void)switchChanged:(UISwitch *)sender {
    NSInteger section = sender.tag / 100;
    NSInteger row = sender.tag % 100;
    NSDictionary *item = self.sections[section][@"items"][row];
    [[NSUserDefaults standardUserDefaults] setBool:sender.isOn forKey:item[@"key"]];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *item = self.sections[indexPath.section][@"items"][indexPath.row];
    NSString *type = item[@"type"];

    if ([type isEqualToString:@"region"]) {
        HatiktokRegionController *vc = [[HatiktokRegionController alloc] initWithStyle:UITableViewStyleInsetGrouped];
        [self.navigationController pushViewController:vc animated:YES];
    } else if ([type isEqualToString:@"text"]) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:item[@"title"] message:@"Entrez une valeur (laisser vide par défaut)" preferredStyle:UIAlertControllerStyleAlert];
        [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
            textField.text = [[NSUserDefaults standardUserDefaults] stringForKey:item[@"key"]];
            textField.keyboardType = UIKeyboardTypeDecimalPad;
        }];
        [alert addAction:[UIAlertAction actionWithTitle:@"Annuler" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Enregistrer" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            NSString *text = alert.textFields.firstObject.text;
            [[NSUserDefaults standardUserDefaults] setObject:text forKey:item[@"key"]];
            [[NSUserDefaults standardUserDefaults] synchronize];
            [tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}

@end

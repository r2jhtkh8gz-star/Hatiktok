#import "SettingsViewController.h"

@interface HatiktokSubPageController : UITableViewController
@property (nonatomic, strong) NSString *pageTitle;
@property (nonatomic, strong) NSArray<NSDictionary *> *groups;
@property (nonatomic, strong) NSArray<NSDictionary *> *regionList;
@end

@interface SettingsViewController () <UISearchResultsUpdating>
@property (nonatomic, strong) NSArray<NSDictionary *> *mainSections;
@property (nonatomic, strong) NSArray<NSDictionary *> *filteredItems;
@property (nonatomic, assign) BOOL isSearching;
@end

@implementation SettingsViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.backgroundColor = [UIColor blackColor];
    self.tableView.backgroundColor = [UIColor blackColor];
    self.tableView.separatorColor = [UIColor colorWithWhite:0.18 alpha:1.0];

    // Barre supérieure : X à gauche, logo H au centre, Done à droite
    UINavigationBarAppearance *navApp = [[UINavigationBarAppearance alloc] init];
    [navApp configureWithOpaqueBackground];
    navApp.backgroundColor = [UIColor blackColor];
    self.navigationController.navigationBar.standardAppearance = navApp;
    self.navigationController.navigationBar.scrollEdgeAppearance = navApp;
    self.navigationController.navigationBar.tintColor = [UIColor whiteColor];

    UILabel *centerLogo = [[UILabel alloc] init];
    centerLogo.text = @"H";
    centerLogo.font = [UIFont systemFontOfSize:22 weight:UIFontWeightBlack];
    centerLogo.textColor = [UIColor whiteColor];
    self.navigationItem.titleView = centerLogo;

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"xmark"] style:UIBarButtonItemStylePlain target:self action:@selector(closeMenu)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Done" style:UIBarButtonItemStyleDone target:self action:@selector(closeMenu)];

    // En-tête : Titre Hatiktok + Barre de recherche + 2 Cartes rapides
    [self setupCustomHeader];
    [self buildMainMenu];

    // Pied de page style NX
    UILabel *footer = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 65)];
    footer.text = @"H A T I K T O K\nMade with love by bagou igui. ♡";
    footer.numberOfLines = 2;
    footer.textAlignment = NSTextAlignmentCenter;
    footer.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    footer.textColor = [UIColor colorWithWhite:0.45 alpha:1.0];
    self.tableView.tableFooterView = footer;
}

- (void)closeMenu {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)setupCustomHeader {
    CGFloat width = [UIScreen mainScreen].bounds.size.width;
    UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 215)];
    headerView.backgroundColor = [UIColor blackColor];

    UILabel *titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(20, 8, width - 40, 38)];
    titleLbl.text = @"Hatiktok";
    titleLbl.font = [UIFont systemFontOfSize:32 weight:UIFontWeightBold];
    titleLbl.textColor = [UIColor whiteColor];
    [headerView addSubview:titleLbl];

    UILabel *subLbl = [[UILabel alloc] initWithFrame:CGRectMake(20, 46, width - 40, 20)];
    subLbl.text = @"Made with love by bagou igui.";
    subLbl.font = [UIFont systemFontOfSize:14];
    subLbl.textColor = [UIColor colorWithWhite:0.55 alpha:1.0];
    [headerView addSubview:subLbl];

    // Barre de recherche intégrée
    UITextField *searchField = [[UITextField alloc] initWithFrame:CGRectMake(16, 76, width - 32, 38)];
    searchField.backgroundColor = [UIColor colorWithWhite:0.12 alpha:1.0];
    searchField.layer.cornerRadius = 11;
    searchField.textColor = [UIColor whiteColor];
    searchField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Search settings" attributes:@{NSForegroundColorAttributeName: [UIColor colorWithWhite:0.5 alpha:1.0]}];
    UIImageView *searchIcon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"magnifyingglass"]];
    searchIcon.tintColor = [UIColor colorWithWhite:0.5 alpha:1.0];
    searchIcon.frame = CGRectMake(10, 9, 18, 18);
    UIView *leftPad = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 34, 36)];
    [leftPad addSubview:searchIcon];
    searchField.leftView = leftPad;
    searchField.leftViewMode = UITextFieldViewModeAlways;
    [searchField addTarget:self action:@selector(searchChanged:) forControlEvents:UIControlEventEditingChanged];
    [headerView addSubview:searchField];

    // 2 Cartes rapides côte à côte (comme Profile Analyzer & Media Vault)
    CGFloat cardW = (width - 44) / 2.0;
    UIButton *leftCard = [self createQuickCardWithFrame:CGRectMake(16, 126, cardW, 78) title:@"Téléchargements" subtitle:@"Vidéos & Musiques" icon:@"arrow.down.circle.fill" color:[UIColor systemBlueColor] tag:1];
    UIButton *rightCard = [self createQuickCardWithFrame:CGRectMake(28 + cardW, 126, cardW, 78) title:@"Sans Publicité" subtitle:@"Fil 100% propre" icon:@"hand.raised.fill" color:[UIColor systemPurpleColor] tag:2];
    [headerView addSubview:leftCard];
    [headerView addSubview:rightCard];

    self.tableView.tableHeaderView = headerView;
}
- (UIButton *)createQuickCardWithFrame:(CGRect)frame title:(NSString *)title subtitle:(NSString *)sub icon:(NSString *)iconName color:(UIColor *)color tag:(NSInteger)tag {
    UIButton *card = [UIButton buttonWithType:UIButtonTypeCustom];
    card.frame = frame;
    card.tag = tag;
    card.backgroundColor = [UIColor colorWithRed:26.0/255.0 green:23.0/255.0 blue:28.0/255.0 alpha:1.0];
    card.layer.cornerRadius = 14;
    [card addTarget:self action:@selector(quickCardTapped:) forControlEvents:UIControlEventTouchUpInside];

    UIImageView *badge = [[UIImageView alloc] initWithFrame:CGRectMake(12, 12, 26, 26)];
    badge.image = [self squareIconWithSymbol:iconName color:color];
    [card addSubview:badge];

    UIImageView *chevron = [[UIImageView alloc] initWithFrame:CGRectMake(frame.size.width - 22, 16, 10, 14)];
    chevron.image = [UIImage systemImageNamed:@"chevron.right"];
    chevron.tintColor = [UIColor colorWithWhite:0.4 alpha:1.0];
    [card addSubview:chevron];

    UILabel *tLbl = [[UILabel alloc] initWithFrame:CGRectMake(12, 42, frame.size.width - 24, 18)];
    tLbl.text = title;
    tLbl.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    tLbl.textColor = [UIColor whiteColor];
    [card addSubview:tLbl];

    UILabel *sLbl = [[UILabel alloc] initWithFrame:CGRectMake(12, 58, frame.size.width - 24, 14)];
    sLbl.text = sub;
    sLbl.font = [UIFont systemFontOfSize:11];
    sLbl.textColor = [UIColor colorWithWhite:0.5 alpha:1.0];
    [card addSubview:sLbl];

    return card;
}

- (void)quickCardTapped:(UIButton *)sender {
    if (sender.tag == 1) {
        [self openSubPageWithId:@"downloads" title:@"Downloads"];
    } else {
        [self openSubPageWithId:@"feed" title:@"Feed & Ads"];
    }
}

- (UIImage *)squareIconWithSymbol:(NSString *)symbolName color:(UIColor *)bgColor {
    CGSize size = CGSizeMake(29, 29);
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:size];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, size.width, size.height) cornerRadius:7.0];
        [bgColor setFill];
        [path fill];

        UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:14 weight:UIImageSymbolWeightSemibold];
        UIImage *symbol = [[UIImage systemImageNamed:symbolName withConfiguration:config] imageWithTintColor:[UIColor whiteColor] renderingMode:UIImageRenderingModeAlwaysOriginal];
        CGSize symSize = symbol.size;
        [symbol drawInRect:CGRectMake((size.width - symSize.width) / 2.0, (size.height - symSize.height) / 2.0, symSize.width, symSize.height)];
    }];
}

- (void)buildMainMenu {
    self.mainSections = @[
        @{
            @"header": @"EXPERIENCE",
            @"rows": @[
                @{@"id": @"feed", @"title": @"Feed", @"icon": @"line.3.horizontal.circle.fill", @"color": [UIColor systemBlueColor]},
                @{@"id": @"playback", @"title": @"Playback", @"icon": @"play.fill", @"color": [UIColor systemRedColor]},
                @{@"id": @"stories", @"title": @"Stories & Posts", @"icon": @"circle.dashed", @"color": [UIColor systemPurpleColor]}
            ]
        },
        @{
            @"header": @"SOCIAL",
            @"rows": @[
                @{@"id": @"profiles", @"title": @"Profiles", @"icon": @"person.crop.circle.fill", @"color": [UIColor systemBlueColor]},
                @{@"id": @"confirmations", @"title": @"Confirmations", @"icon": @"checkmark.shield.fill", @"color": [UIColor systemGreenColor]}
            ]
        },
        @{
            @"header": @"CUSTOMIZATION",
            @"rows": @[
                @{@"id": @"interface", @"title": @"Interface", @"icon": @"slider.horizontal.3", @"color": [UIColor systemIndigoColor]},
                @{@"id": @"ads", @"title": @"Ads", @"icon": @"megaphone.fill", @"color": [UIColor systemRedColor]}
            ]
        },
        @{
            @"header": @"PREFERENCES",
            @"rows": @[
                @{@"id": @"downloads", @"title": @"Downloads", @"icon": @"arrow.down.circle.fill", @"color": [UIColor systemGreenColor]},
                @{@"id": @"region", @"title": @"Region & Account Preferences", @"icon": @"globe", @"color": [UIColor systemBlueColor]}
            ]
        },
        @{
            @"header": @"ABOUT AND SUPPORT",
            @"rows": @[
                @{@"id": @"about", @"title": @"About Hatiktok", @"icon": @"heart.fill", @"color": [UIColor systemRedColor]}
            ]
        }
    ];
}

- (void)searchChanged:(UITextField *)field {
    NSString *query = [field.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    if (query.length == 0) {
        self.isSearching = NO;
        [self.tableView reloadData];
        return;
    }
    self.isSearching = YES;
    NSMutableArray *matches = [NSMutableArray array];
    for (NSDictionary *sec in self.mainSections) {
        for (NSDictionary *row in sec[@"rows"]) {
            if ([row[@"title"] rangeOfString:query options:NSCaseInsensitiveSearch].location != NSNotFound) {
                [matches addObject:row];
            }
        }
    }
    self.filteredItems = matches;
    [self.tableView reloadData];
}
#pragma mark - TableView DataSource & Delegate (Menu Principal)

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.isSearching ? 1 : self.mainSections.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.isSearching) return self.filteredItems.count;
    return [self.mainSections[section][@"rows"] count];
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (self.isSearching) return @"RESULTS";
    return self.mainSections[section][@"header"];
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    UITableViewHeaderFooterView *header = (UITableViewHeaderFooterView *)view;
    header.textLabel.textColor = [UIColor colorWithWhite:0.55 alpha:1.0];
    header.textLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MainCell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"MainCell"];
        cell.backgroundColor = [UIColor colorWithRed:26.0/255.0 green:23.0/255.0 blue:28.0/255.0 alpha:1.0];
        cell.textLabel.textColor = [UIColor whiteColor];
        cell.textLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        UIView *selBg = [[UIView alloc] init];
        selBg.backgroundColor = [UIColor colorWithWhite:0.18 alpha:1.0];
        cell.selectedBackgroundView = selBg;
    }
    NSDictionary *item = self.isSearching ? self.filteredItems[indexPath.row] : self.mainSections[indexPath.section][@"rows"][indexPath.row];
    cell.textLabel.text = item[@"title"];
    cell.imageView.image = [self squareIconWithSymbol:item[@"icon"] color:item[@"color"]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *item = self.isSearching ? self.filteredItems[indexPath.row] : self.mainSections[indexPath.section][@"rows"][indexPath.row];
    [self openSubPageWithId:item[@"id"] title:item[@"title"]];
}

- (void)openSubPageWithId:(NSString *)pageId title:(NSString *)title {
    if ([pageId isEqualToString:@"about"]) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Hatiktok" message:@"Version 1.0 • Édition Personnalisée\nDéveloppé par bagou igui." preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }

    HatiktokSubPageController *subVC = [[HatiktokSubPageController alloc] initWithStyle:UITableViewStyleInsetGrouped];
    subVC.pageTitle = title;
    subVC.groups = [self groupsForPageId:pageId];
    [self.navigationController pushViewController:subVC animated:YES];
}

- (NSArray<NSDictionary *> *)groupsForPageId:(NSString *)pageId {
    if ([pageId isEqualToString:@"feed"] || [pageId isEqualToString:@"ads"]) {
        return @[
            @{
                @"header": @"FILTRES DU FIL",
                @"footer": @"Supprime automatiquement les vidéos sponsorisées et publicités de votre fil Pour Toi.",
                @"items": @[
                    @{@"title": @"Supprimer les publicités", @"key": @"hide_ads", @"type": @"switch", @"icon": @"hand.raised.fill", @"color": [UIColor systemRedColor]},
                    @{@"title": @"Copier la description", @"key": @"copy_decription", @"type": @"switch", @"icon": @"doc.on.doc.fill", @"color": [UIColor systemBlueColor]}
                ]
            }
        ];
    } else if ([pageId isEqualToString:@"playback"]) {
        return @[
            @{
                @"header": @"CONTRÔLES DE LECTURE",
                @"footer": @"Active le passage automatique à la vidéo suivante et la barre de progression interactive.",
                @"items": @[
                    @{@"title": @"Auto-scroll (Vidéo suivante)", @"key": @"auto_play", @"type": @"switch", @"icon": @"arrow.down.to.line", @"color": [UIColor systemGreenColor]},
                    @{@"title": @"Afficher la barre de progression", @"key": @"show_porgress_bar", @"type": @"switch", @"icon": @"slider.horizontal.below.rectangle", @"color": [UIColor systemOrangeColor]}
                ]
            }
        ];
    } else if ([pageId isEqualToString:@"downloads"] || [pageId isEqualToString:@"stories"]) {
        return @[
            @{
                @"header": @"TÉLÉCHARGEMENTS SANS FILIGRANE",
                @"footer": @"Maintenez votre doigt appuyé sur n'importe quelle vidéo, photo ou story pour afficher le menu Hatiktok.",
                @"items": @[
                    @{@"title": @"Télécharger les vidéos & stories", @"key": @"dw_videos", @"type": @"switch", @"icon": @"arrow.down.circle.fill", @"color": [UIColor systemBlueColor]},
                    @{@"title": @"Télécharger les musiques", @"key": @"dw_musics", @"type": @"switch", @"icon": @"music.note", @"color": [UIColor systemPinkColor]},
                    @{@"title": @"Copier le lien vidéo", @"key": @"copy_video_link", @"type": @"switch", @"icon": @"link", @"color": [UIColor systemCyanColor]},
                    @{@"title": @"Copier le lien musique", @"key": @"copy_music_link", @"type": @"switch", @"icon": @"link.badge.plus", @"color": [UIColor systemIndigoColor]}
                ]
            }
        ];
    } else if ([pageId isEqualToString:@"interface"]) {
        return @[
            @{
                @"header": @"APPARENCE DU LECTEUR",
                @"footer": @"Ajoute un bouton œil en haut à droite pour masquer tous les boutons de l'écran.",
                @"items": @[
                    @{@"title": @"Bouton masquer l'interface", @"key": @"remove_elements_button", @"type": @"switch", @"icon": @"eye.slash.fill", @"color": [UIColor systemPurpleColor]},
                    @{@"title": @"Ouvrir les liens dans Safari", @"key": @"openInBrowser", @"type": @"switch", @"icon": @"safari.fill", @"color": [UIColor systemBlueColor]}
                ]
            }
        ];
    } else if ([pageId isEqualToString:@"profiles"]) {
        return @[
            @{
                @"header": @"OUTILS DE PROFIL",
                @"footer": @"Appuyez longuement sur une photo de profil ou une bio pour enregistrer ou copier.",
                @"items": @[
                    @{@"title": @"Enregistrer photo de profil", @"key": @"save_profile", @"type": @"switch", @"icon": @"person.crop.circle.badge.checkmark", @"color": [UIColor systemBlueColor]},
                    @{@"title": @"Copier les infos du profil", @"key": @"copy_profile_information", @"type": @"switch", @"icon": @"person.text.rectangle.fill", @"color": [UIColor systemPurpleColor]},
                    @{@"title": @"Bio étendue (222 caractères)", @"key": @"extended_bio", @"type": @"switch", @"icon": @"text.alignleft", @"color": [UIColor systemIndigoColor]},
                    @{@"title": @"Commentaires étendus (240 car.)", @"key": @"extendedComment", @"type": @"switch", @"icon": @"bubble.left.and.bubble.right.fill", @"color": [UIColor systemTealColor]}
                ]
            },
            @{
                @"header": @"PERSONNALISATION DU PROFIL",
                @"footer": @"Laissez le champ vide pour conserver vos vrais chiffres.",
                @"items": @[
                    @{@"title": @"Badge vérifié bleu", @"key": @"fake_verify", @"type": @"switch", @"icon": @"checkmark.seal.fill", @"color": [UIColor systemCyanColor]},
                    @{@"title": @"Activer compteurs personnalisés", @"key": @"en_fake", @"type": @"switch", @"icon": @"sparkles", @"color": [UIColor systemOrangeColor]},
                    @{@"title": @"Nombre d'abonnés", @"key": @"follower_count", @"type": @"text", @"icon": @"person.2.fill", @"color": [UIColor systemPinkColor]},
                    @{@"title": @"Nombre d'abonnements", @"key": @"following_count", @"type": @"text", @"icon": @"person.fill.checkmark", @"color": [UIColor systemGreenColor]}
                ]
            }
        ];
    } else if ([pageId isEqualToString:@"confirmations"]) {
        return @[
            @{
                @"header": @"PROTECTION ANTI-CLIC",
                @"footer": @"Affiche une fenêtre de confirmation avant de valider l'action.",
                @"items": @[
                    @{@"title": @"Confirmer les J'aime", @"key": @"like_confirm", @"type": @"switch", @"icon": @"heart.fill", @"color": [UIColor systemRedColor]},
                    @{@"title": @"Confirmer les abonnements", @"key": @"follow_confirm", @"type": @"switch", @"icon": @"person.badge.plus", @"color": [UIColor systemGreenColor]},
                    @{@"title": @"Confirmer J'aime commentaire", @"key": @"like_comment_confirm", @"type": @"switch", @"icon": @"hand.thumbsup.fill", @"color": [UIColor systemOrangeColor]},
                    @{@"title": @"Confirmer Je n'aime pas", @"key": @"dislike_comment_confirm", @"type": @"switch", @"icon": @"hand.thumbsdown.fill", @"color": [UIColor systemGrayColor]}
                ]
            }
        ];
    } else {
        // Region & Account Preferences
        return @[
            @{
                @"header": @"CHANGEMENT DE PAYS",
                @"footer": @"Permet d'explorer les tendances d'un autre pays.",
                @"items": @[
                    @{@"title": @"Activer le changement de région", @"key": @"en_region", @"type": @"switch", @"icon": @"globe", @"color": [UIColor systemBlueColor]},
                    @{@"title": @"Pays sélectionné", @"key": @"region", @"type": @"region", @"icon": @"flag.fill", @"color": [UIColor systemOrangeColor]}
                ]
            }
        ];
    }
}

@end

#pragma mark - Sous-Pages (Feed, Playback, Downloads, Region...)

@implementation HatiktokSubPageController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.title = self.pageTitle;
    self.view.backgroundColor = [UIColor blackColor];
    self.tableView.backgroundColor = [UIColor blackColor];
    self.tableView.separatorColor = [UIColor colorWithWhite:0.18 alpha:1.0];

    self.regionList = @[
        @{@"area": @"Tchad 🇹🇩", @"code": @"TD", @"mcc": @"622", @"mnc": @"01"},
        @{@"area": @"France 🇫🇷", @"code": @"FR", @"mcc": @"208", @"mnc": @"10"},
        @{@"area": @"États-Unis 🇺🇸", @"code": @"US", @"mcc": @"310", @"mnc": @"00"},
        @{@"area": @"Royaume-Uni 🇬🇧", @"code": @"GB", @"mcc": @"234", @"mnc": @"30"},
        @{@"area": @"Canada 🇨🇦", @"code": @"CA", @"mcc": @"302", @"mnc": @"720"},
        @{@"area": @"Arabie Saoudite 🇸🇦", @"code": @"SA", @"mcc": @"420", @"mnc": @"01"},
        @{@"area": @"Émirats Arabes Unis 🇦🇪", @"code": @"AE", @"mcc": @"424", @"mnc": @"02"},
        @{@"area": @"Algérie 🇩🇿", @"code": @"DZ", @"mcc": @"603", @"mnc": @"01"},
        @{@"area": @"Égypte 🇪🇬", @"code": @"EG", @"mcc": @"602", @"mnc": @"01"},
        @{@"area": @"Soudan 🇸🇩", @"code": @"SD", @"mcc": @"634", @"mnc": @"01"},
        @{@"area": @"Allemagne 🇩🇪", @"code": @"DE", @"mcc": @"262", @"mnc": @"01"},
        @{@"area": @"Italie 🇮🇹", @"code": @"IT", @"mcc": @"222", @"mnc": @"10"},
        @{@"area": @"Turquie 🇹🇷", @"code": @"TR", @"mcc": @"286", @"mnc": @"01"},
        @{@"area": @"Brésil 🇧🇷", @"code": @"BR", @"mcc": @"724", @"mnc": @"06"},
        @{@"area": @"Japon 🇯🇵", @"code": @"JP", @"mcc": @"440", @"mnc": @"00"},
        @{@"area": @"Corée du Sud 🇰🇷", @"code": @"KR", @"mcc": @"450", @"mnc": @"05"}
    ];
}

- (UIImage *)squareIconWithSymbol:(NSString *)symbolName color:(UIColor *)bgColor {
    CGSize size = CGSizeMake(29, 29);
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:size];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, size.width, size.height) cornerRadius:7.0];
        [bgColor setFill];
        [path fill];

        UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:14 weight:UIImageSymbolWeightSemibold];
        UIImage *symbol = [[UIImage systemImageNamed:symbolName withConfiguration:config] imageWithTintColor:[UIColor whiteColor] renderingMode:UIImageRenderingModeAlwaysOriginal];
        CGSize symSize = symbol.size;
        [symbol drawInRect:CGRectMake((size.width - symSize.width) / 2.0, (size.height - symSize.height) / 2.0, symSize.width, symSize.height)];
    }];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.groups.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [self.groups[section][@"items"] count];
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.groups[section][@"header"];
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return self.groups[section][@"footer"];
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    UITableViewHeaderFooterView *header = (UITableViewHeaderFooterView *)view;
    header.textLabel.textColor = [UIColor whiteColor];
    header.textLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
}

- (void)tableView:(UITableView *)tableView willDisplayFooterView:(UIView *)view forSection:(NSInteger)section {
    UITableViewHeaderFooterView *footer = (UITableViewHeaderFooterView *)view;
    footer.textLabel.textColor = [UIColor colorWithWhite:0.55 alpha:1.0];
    footer.textLabel.font = [UIFont systemFontOfSize:12];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    cell.backgroundColor = [UIColor colorWithRed:26.0/255.0 green:23.0/255.0 blue:28.0/255.0 alpha:1.0];
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.textLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    cell.detailTextLabel.textColor = [UIColor colorWithWhite:0.55 alpha:1.0];

    NSDictionary *item = self.groups[indexPath.section][@"items"][indexPath.row];
    cell.textLabel.text = item[@"title"];
    cell.imageView.image = [self squareIconWithSymbol:item[@"icon"] color:item[@"color"]];

    NSString *type = item[@"type"];
    NSString *key = item[@"key"];
    NSUserDefaults *prefs = [NSUserDefaults standardUserDefaults];

    if ([type isEqualToString:@"switch"]) {
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        UISwitch *sw = [[UISwitch alloc] init];
        sw.onTintColor = [UIColor systemGreenColor];
        sw.on = [prefs boolForKey:key];
        sw.accessibilityIdentifier = key;
        [sw addTarget:self action:@selector(switchToggled:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
    } else if ([type isEqualToString:@"region"]) {
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        NSDictionary *saved = [prefs dictionaryForKey:@"region"];
        cell.detailTextLabel.text = saved[@"area"] ?: @"Tchad 🇹🇩";
    } else if ([type isEqualToString:@"text"]) {
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        NSString *val = [prefs stringForKey:key];
        cell.detailTextLabel.text = val.length > 0 ? val : @"Défaut";
    }
    return cell;
}

- (void)switchToggled:(UISwitch *)sender {
    if (sender.accessibilityIdentifier) {
        [[NSUserDefaults standardUserDefaults] setBool:sender.isOn forKey:sender.accessibilityIdentifier];
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *item = self.groups[indexPath.section][@"items"][indexPath.row];
    NSString *type = item[@"type"];
    NSString *key = item[@"key"];

    if ([type isEqualToString:@"region"]) {
        UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Choisir un pays" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
        for (NSDictionary *reg in self.regionList) {
            [sheet addAction:[UIAlertAction actionWithTitle:reg[@"area"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                [[NSUserDefaults standardUserDefaults] setObject:reg forKey:@"region"];
                [self.tableView reloadData];
            }]];
        }
        [sheet addAction:[UIAlertAction actionWithTitle:@"Annuler" style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:sheet animated:YES completion:nil];
    } else if ([type isEqualToString:@"text"]) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:item[@"title"] message:@"Entrez un nombre (ou laissez vide pour la valeur réelle) :" preferredStyle:UIAlertControllerStyleAlert];
        [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
            tf.keyboardType = UIKeyboardTypeNumberPad;
            tf.text = [[NSUserDefaults standardUserDefaults] stringForKey:key];
        }];
        [alert addAction:[UIAlertAction actionWithTitle:@"Enregistrer" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            NSString *val = alert.textFields.firstObject.text;
            [[NSUserDefaults standardUserDefaults] setObject:val forKey:key];
            [self.tableView reloadData];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Annuler" style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}

@end

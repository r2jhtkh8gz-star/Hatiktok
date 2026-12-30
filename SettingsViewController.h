#import "SettingsViewController.h"

@interface HatiktokRegionPickerController : UITableViewController
@property (nonatomic, strong) NSArray<NSDictionary *> *regions;
@property (nonatomic, copy) void (^onSelect)(void);
@end

@interface SettingsViewController ()
@property (nonatomic, strong) NSArray<NSDictionary *> *sections;
@property (nonatomic, strong) NSArray<NSDictionary *> *regionList;
@end

@implementation SettingsViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.title = @"Hatiktok";

    // Style sombre pur façon Réglages iOS
    self.view.backgroundColor = [UIColor blackColor];
    self.tableView.backgroundColor = [UIColor blackColor];
    self.tableView.separatorColor = [UIColor colorWithWhite:0.20 alpha:1.0];

    UINavigationBarAppearance *navAppearance = [[UINavigationBarAppearance alloc] init];
    [navAppearance configureWithOpaqueBackground];
    navAppearance.backgroundColor = [UIColor blackColor];
    navAppearance.titleTextAttributes = @{
        NSForegroundColorAttributeName: [UIColor whiteColor],
        NSFontAttributeName: [UIFont boldSystemFontOfSize:18]
    };
    self.navigationController.navigationBar.standardAppearance = navAppearance;
    self.navigationController.navigationBar.scrollEdgeAppearance = navAppearance;
    self.navigationController.navigationBar.tintColor = [UIColor whiteColor];

    // Bouton fermer (X) à gauche et bouton Terminé à droite
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"xmark"] style:UIBarButtonItemStylePlain target:self action:@selector(closeMenu)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Terminé" style:UIBarButtonItemStyleDone target:self action:@selector(closeMenu)];

    // Signature Hatiktok en bas de page
    UILabel *footerLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 60)];
    footerLabel.text = @"Hatiktok • Édition Personnalisée\nDéveloppé par bagou igui";
    footerLabel.numberOfLines = 2;
    footerLabel.textAlignment = NSTextAlignmentCenter;
    footerLabel.font = [UIFont systemFontOfSize:12 weight:UIFontMedium];
    footerLabel.textColor = [UIColor colorWithWhite:0.45 alpha:1.0];
    self.tableView.tableFooterView = footerLabel;

    [self setupRegions];
    [self buildSections];
}

- (void)closeMenu {
    [self dismissViewControllerAnimated:YES completion:nil];
}

// Générateur d'icône carrée colorée (SF Symbol sur fond arrondi)
- (UIImage *)squareIconWithSymbol:(NSString *)symbolName color:(UIColor *)bgColor {
    CGSize size = CGSizeMake(30, 30);
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:size];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, size.width, size.height) cornerRadius:7.0];
        [bgColor setFill];
        [path fill];

        UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:15 weight:UIImageSymbolWeightSemibold];
        UIImage *symbol = [[UIImage systemImageNamed:symbolName withConfiguration:config] imageWithTintColor:[UIColor whiteColor] renderingMode:UIImageRenderingModeAlwaysOriginal];
        CGSize symSize = symbol.size;
        [symbol drawInRect:CGRectMake((size.width - symSize.width) / 2.0, (size.height - symSize.height) / 2.0, symSize.width, symSize.height)];
    }];
}


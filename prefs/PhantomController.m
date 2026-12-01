#import <UIKit/UIKit.h>
#import <MapKit/MapKit.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
static NSString *const path = @"/var/mobile/Library/Preferences/com.example.phantomlocation.plist";
static NSMutableDictionary *prefs(void) {
    return [[NSDictionary dictionaryWithContentsOfFile:path] mutableCopy] ?: [NSMutableDictionary dictionary];
}
@interface PhantomMap : UIViewController <UISearchBarDelegate>
@property(nonatomic,strong) MKMapView *map;
@property(nonatomic,strong) MKLocalSearch *search;
@end
@implementation PhantomMap
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Choose location";
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    self.map = [MKMapView new];
    UISearchBar *bar = [UISearchBar new]; bar.delegate = self; bar.placeholder = @"Search city or address";
    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[bar,self.map]];
    stack.axis = UILayoutConstraintAxisVertical; stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [stack.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [stack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]]];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemSave target:self action:@selector(save)];
    NSDictionary *p = prefs();
    CLLocationCoordinate2D c = p[@"Latitude"] && p[@"Longitude"] ? CLLocationCoordinate2DMake([p[@"Latitude"] doubleValue],[p[@"Longitude"] doubleValue]) : CLLocationCoordinate2DMake(24.7136,46.6753);
    [self.map setRegion:MKCoordinateRegionMakeWithDistance(c,18000,18000) animated:NO];
    UILabel *cross = [UILabel new]; cross.text = @"+"; cross.font = [UIFont boldSystemFontOfSize:32]; cross.textColor = UIColor.systemRedColor; cross.translatesAutoresizingMaskIntoConstraints = NO;
    [self.map addSubview:cross]; [NSLayoutConstraint activateConstraints:@[[cross.centerXAnchor constraintEqualToAnchor:self.map.centerXAnchor],[cross.centerYAnchor constraintEqualToAnchor:self.map.centerYAnchor]]];
}
- (void)searchBarSearchButtonClicked:(UISearchBar *)bar {
    [bar resignFirstResponder]; [self.search cancel];
    MKLocalSearchRequest *r = [MKLocalSearchRequest new]; r.naturalLanguageQuery = bar.text; r.region = self.map.region;
    self.search = [[MKLocalSearch alloc] initWithRequest:r];
    [self.search startWithCompletionHandler:^(MKLocalSearchResponse *response,NSError *error){
        MKMapItem *item = response.mapItems.firstObject;
        if (item && !error) dispatch_async(dispatch_get_main_queue(), ^{ [self.map setRegion:MKCoordinateRegionMakeWithDistance(item.placemark.coordinate,3000,3000) animated:YES]; });
    }];
}
- (void)save {
    CLLocationCoordinate2D c = self.map.centerCoordinate;
    if (!CLLocationCoordinate2DIsValid(c)) return;
    NSMutableDictionary *p = prefs(); p[@"Latitude"] = @(c.latitude); p[@"Longitude"] = @(c.longitude);
    if ([p writeToFile:path atomically:YES]) [self.navigationController popViewControllerAnimated:YES];
    else { UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Save failed" message:@"Preferences could not be written." preferredStyle:UIAlertControllerStyleAlert]; [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]]; [self presentViewController:a animated:YES completion:nil]; }
}
@end
@interface PhantomController : PSListController
@end
@implementation PhantomController
- (NSArray *)specifiers {
    if (!_specifiers) {
        PSSpecifier *toggle = [PSSpecifier preferenceSpecifierNamed:@"Enabled" target:self set:@selector(setEnabled:specifier:) get:@selector(enabled:) detail:nil cell:PSSwitchCell edit:nil];
        PSSpecifier *map = [PSSpecifier preferenceSpecifierNamed:@"Choose location" target:self set:NULL get:NULL detail:PhantomMap.class cell:PSLinkCell edit:nil];
        _specifiers = [@[toggle,map] mutableCopy];
    }
    return _specifiers;
}
- (id)enabled:(PSSpecifier *)s { return @([prefs()[@"Enabled"] boolValue]); }
- (void)setEnabled:(id)value specifier:(PSSpecifier *)s {
    NSMutableDictionary *p = prefs();
    if ([value boolValue] && (!p[@"Latitude"] || !p[@"Longitude"])) { [self reloadSpecifier:s]; return; }
    p[@"Enabled"] = @([value boolValue]); [p writeToFile:path atomically:YES]; [self reloadSpecifier:s];
}
@end

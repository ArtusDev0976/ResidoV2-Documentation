using Avalonia.Media;
using Avalonia.VisualTree;
using Avalonia;
using Avalonia.Controls;
using Avalonia.Headless;
using Avalonia.Media.Imaging;
using Avalonia.Threading;
using CommunityToolkit.Mvvm.Input;
using Resido.Models;
using Resido.ViewModels;
using Resido.Views;
using Resido.Services;
using System.Globalization;
CultureInfo.CurrentCulture=CultureInfo.GetCultureInfo("fr-FR");
AppBuilder.Configure<PreviewApp>().UseSkia().UseHeadless(new AvaloniaHeadlessPlatformOptions{UseHeadlessDrawing=false}).SetupWithoutStarting();
typeof(Resido.App).GetProperty("Services")!.SetValue(null,new DemoProvider());

void Capture(string name, UserControl view, object model, int width=1000, int? height=null) {
 if(args.Contains("--missing") && File.Exists($"docs/guide-comptabilite/captures/{name}.png")) return;
 view.DataContext=model;view.Background=Brushes.White;
 var window=new Window{Width=width,Height=1800,Content=view};window.Show();Dispatcher.UIThread.RunJobs();
 view.Measure(new Size(width,double.PositiveInfinity));
 var h=height ?? Math.Max(200,(int)Math.Ceiling(view.DesiredSize.Height));
 window.Height=h;Dispatcher.UIThread.RunJobs();AvaloniaHeadlessPlatform.ForceRenderTimerTick();Dispatcher.UIThread.RunJobs();
 using var image=new RenderTargetBitmap(new PixelSize(width*3,h*3),new Vector(288,288));image.Render(view);image.Save($"docs/guide-comptabilite/captures/{name}.png");window.Close();Console.WriteLine($"{name}: {width*3}x{h*3}");
}
foreach(var kind in new[]{"compte","facture","generer","appel","cotisations","relances","synthese","pieces","plan","budget","reporting","partenaire-banque"}) {
 UserControl view=kind switch{"partenaire-banque"=>new PrestataireFormView(),"compte"=>new CompteBancaireFormView(),"facture"=>new FactureFormView(),"generer"=>new CotisationGenererView(),"appel"=>new CotisationAppelEmissionFormView(),"cotisations"=>new CotisationsView(),"relances"=>new RelancesView(),"budget" or "reporting"=>new BudgetsReportingView(),_=>new TresorerieAvanceeView()};
 var form=kind is "compte" or "facture" or "generer" or "appel" or "partenaire-banque";
 Capture(kind,view,new DemoA(kind),form?850:1640,form?null:600);
}
foreach(var kind in new[]{"saisie","frais-saisie","acompte","cotisation","paysagiste","frais","don","controle","transfert","releve","overview"})
 Capture(kind,kind=="overview"?new BanqueView():new BanqueFormView(),new DemoBank(kind),1100,kind=="overview"?650:null);
typeof(Resido.App).GetProperty("Services")!.SetValue(null,null);
var invoice = new BanqueViewModel(null!,null!,new LotissementSessionService(new CurrentUserService(null!)),null!);
var operation=new BanqueOperation{Id=42,Montant=-480,Libelle="VIR SEPA Jardin Exemple REF PAY-2026-041",ImportCle="demo",DateMouvement=new(2026,10,19)};
void Set(string name,object value)=>typeof(BanqueViewModel).GetField(name,System.Reflection.BindingFlags.Instance|System.Reflection.BindingFlags.NonPublic)!.SetValue(invoice,value);
Set("_selection",operation);Set("_factureMouvement",operation);Set("_compte",new CompteBancaire{Id=1,Banque="CIC",Libelle="Compte courant"});
invoice.FactureLibelle="Entretien des espaces verts — octobre";invoice.FactureDate=new(2026,10,12);invoice.FactureNumero="PAY-2026-041";
invoice.FactureCategories.Add(new(){Id=1,Nom="espaces verts"});invoice.FactureCategories.Add(new(){Id=2,Nom="banque"});
invoice.FacturePartenaires.Add(new(){Id=1,Nom="Jardin Exemple",TypeService="jardinier"});invoice.FacturePartenaires.Add(new(){Id=2,Nom="CIC — exemple",TypeService="banque"});
invoice.Message="Partenaire non identifié : choisissez un partenaire existant, une création manuelle ou une création automatique.";
invoice.Panel="detail";Capture("debit-importe",new BanqueFormView(),invoice);
foreach(var mode in new[]{"existant","manuel","automatique"}) {
 invoice.ChoisirPartenaireFactureCommand.Execute(mode);
 if(mode=="existant") invoice.FacturePartenaire=invoice.FacturePartenaires[0];
 else {invoice.FactureNomPartenaire="Jardin Exemple";invoice.FactureService="jardinier";}
 invoice.Panel="creation_facture";Capture("facture-import-"+mode,new BanqueFormView(),invoice);
}
invoice.ChoisirPartenaireFactureCommand.Execute("existant");invoice.FacturePartenaire=invoice.FacturePartenaires[1];
operation.Montant=-12;operation.Libelle="PRLV CIC FRAIS OCTOBRE";invoice.FactureLibelle="Services bancaires — octobre";invoice.FactureNumero="BANQUE-2026-10";
Capture("facture-banque",new BanqueFormView(),invoice);
public class PreviewApp:Resido.App {
 public override void Initialize(){var source=new Resido.App();source.Initialize();var resources=source.Resources;source.Resources=new ResourceDictionary();Resources=resources;while(source.Styles.Count>0){var style=source.Styles[0];source.Styles.RemoveAt(0);Styles.Add(style);}RequestedThemeVariant=Avalonia.Styling.ThemeVariant.Light;}
 public override void OnFrameworkInitializationCompleted(){}
}
public class DemoA(string kind){
 public Strings T=>Strings.Instance;
 public string FormNom=>"CIC — exemple";public string FormTypeService=>"banque";public string FormContact=>"Votre conseiller";public string FormEmail=>"";public string FormTelephone=>"";public string FormSiteWeb=>"";public string FormAdresse=>"";public string FormSiret=>"";
 public IReadOnlyList<LocalizedOption> TypesService=>LocalizedOption.List("option.type_service","eau","assurance","jardinier","entretien","travaux","electricite","administratif","banque","autre");
 public bool IsViewSynthese=>kind=="synthese";public bool IsViewPieces=>kind=="pieces";public bool IsViewPlan=>kind=="plan";public bool IsViewRapprochement=>false;public bool IsViewBudget=>kind=="budget";public bool IsViewReporting=>kind=="reporting";
 public bool IsLoading=>false;public bool IsSaving=>false;public bool IsSearchOpen=>false;public bool ShowValidationErrors=>false;public bool IsSending=>false;public bool IsProgressVisible=>false;
 public Lotissement FormLotissement{get;}=new(){Id=1,Nom="ASL Les Jardins — exemple"};public Lotissement[] AvailableLotissements=>[FormLotissement];public bool IsFormLotissementEditable=>true;
 public string FormLibelle=>kind=="compte"?"Compte courant":kind=="budget"?"Entretien annuel des espaces verts":"Entretien des espaces verts — octobre";
 public string FormBanque=>"CIC";public string FormIban=>"IBAN du compte de l’ASL";public string FormBic=>"BIC de la banque";public string FormAgence=>"Agence de l’ASL";public string FormAdresseAgence=>"Adresse de votre agence";public string FormTypeCompte=>"courant";public bool FormActif=>true;public decimal FormSoldeOuverture=>1000;public DateTime FormDateOuverture=>new(2026,1,1);
 public IReadOnlyList<LocalizedOption> TypesCompte=>LocalizedOption.List("option.compte_type","courant","epargne");
 public Prestataire FormPrestataire{get;}=new(){Id=1,Nom="Jardin Exemple"};public Prestataire[] AvailablePrestataires=>[FormPrestataire];public CategorieBudget FormCategorie{get;}=new(){Id=1,Nom="Espaces verts"};public CategorieBudget[] AvailableCategories=>[FormCategorie];public string FormNumeroFacture=>"PAY-2026-041";public decimal FormMontant=>480;public DateTime FormDateFacture=>new(2026,10,12);public DateTime FormDateEcheance=>new(2026,11,12);public bool FormRecurrente=>false;public string FormPeriodicite=>"mensuelle";public IReadOnlyList<LocalizedOption> Periodicites=>LocalizedOption.List("option.periodicite","mensuelle","annuelle");
 public int[] AvailableYears=>[2025,2026,2027];public int SelectedYear=>2026;public string SelectedLotissementLabel=>FormLotissement.Nom;public string NomLotissement=>FormLotissement.Nom;
 public int FormAnnee=>2026;public string FormPeriode=>"Annuel";public IReadOnlyList<LocalizedOption> PeriodeOptions=>LocalizedOption.List("option.periode","Annuel","Semestriel","Trimestriel","Mensuel");public int LotsAGenerer=>12;public bool IsTypeAcompte=>true;public bool IsTypeAppelCotisation=>false;public bool IsFixedMode=>true;public bool IsGlobalMode=>false;public decimal FormMontantParLot=>150;public decimal FormMontantGlobal=>5400;public bool IsBudgetInfoVisible=>kind!="appel";public string BudgetInfo=>"Budget annuel : 5 400 € · 12 lots · Cotisation annuelle : 450 € par lot (exemple).";public string BtnCreerLabel=>"Créer les 12 cotisations";
 public bool TypeIsAcompte=>true;public bool TypeIsAppelCotisation=>false;public bool IsAcompteModeSelectorVisible=>true;public bool AcompteIdentiqueTousLots=>true;public string Montant=>"150,00";public string MontantLabel=>"Montant de l’acompte par lot";public DateTime DateEmission=>FormDateFacture;public DateTime DateEcheance=>FormDateEcheance;public bool IsBudgetMontantInfoVisible=>false;
 public bool IsFilterTous=>true;public bool IsFilterEnAttente=>false;public bool IsFilterAcompte=>false;public bool IsFilterSoldee=>false;public bool IsFilterImpayee=>false;public bool HasSelection=>false;public int CountTous=>0;public int CountEnAttente=>0;public int CountAcompte=>0;public int CountSoldee=>0;public int CountImpayee=>0;public object[] FilteredRows=>[];
 public bool IsViewRelances=>true;public bool IsViewARelancer=>false;public bool IsFilterEnvoyee=>false;public bool IsFilterRepondue=>false;public bool IsFilterIgnoree=>false;public bool IsFilterRegularisee=>false;
 public object[] SynthesesComptes=>[new {Lotissement="Les Jardins (exemple)",Libelle="CIC · Compte courant",SoldeOuverture=1000m,TotalCredits=550m,TotalDebits=492m,SoldeCalcule=1058m,MouvementsNonRapproches=5,MontantNonRapproche=1042m}];
 public object[] Pieces=>[new{DatePiece=new DateOnly(2026,10,19),Lotissement="Les Jardins",Libelle="Frais de tenue de compte",TypePiece="banque",Reference="mouvement #5"}];
 public object[] LignesSelectionnees=>[new{NumeroCompte="627000",LibelleCompte="Services bancaires",Debit=12m,Credit=0m},new{NumeroCompte="512000",LibelleCompte="Banque",Debit=0m,Credit=12m}];
 public object[] PlanComptable=>[new{Numero="512000",Libelle="Banque",TypeCompte="actif",Classe=5},new{Numero="580000",Libelle="Virements internes",TypeCompte="actif",Classe=5},new{Numero="627000",Libelle="Services bancaires",TypeCompte="charge",Classe=6},new{Numero="706000",Libelle="Cotisations",TypeCompte="produit",Classe=7},new{Numero="419100",Libelle="Avances des propriétaires",TypeCompte="passif",Classe=4},new{Numero="471000",Libelle="Compte d’attente",TypeCompte="passif",Classe=4}];
 public decimal TotalPrevu=>5400;public decimal TotalReel=>480;public decimal EcartGlobal=>4920;public decimal FormMontantPrevu=>5400;public int[] AvailableSourceYears=>[2025];public int SelectedSourceYear=>2025;
 public BudgetLigneRow[] LignesBudget=>[new(new LigneBudget{Id=1,Libelle="Entretien annuel des espaces verts",MontantPrevu=5400},"Espaces verts")];public BudgetComparaisonReportingRow[] Comparaisons=>[new("Espaces verts",5400,480)];
 public ReportingLotissementRow[] ReportingLotissements=>[new("Les Jardins (exemple)",5400,450,480,0)];public ReportingProprietaireRow[] ReportingProprietaires=>[new("Camille Martin","12","Les Jardins",450,450,0)];
 public IRelayCommand SaveCommand{get;}=new RelayCommand(()=>{});public IRelayCommand CloseDialogCommand=>SaveCommand;public IRelayCommand SetViewModeCommand=>SaveCommand;public IRelayCommand GenererPiecesManquantesCommand=>SaveCommand;public IRelayCommand SaveLigneCommand=>SaveCommand;public IRelayCommand ReprendreBudgetCommand=>SaveCommand;public IRelayCommand ExportCsvCommand=>SaveCommand;public IRelayCommand ExportExcelCommand=>SaveCommand;public IRelayCommand ExportPdfCommand=>SaveCommand;public IRelayCommand GenererCommand=>SaveCommand;public IRelayCommand CloseCommand=>SaveCommand;public IRelayCommand ConfirmerCommand=>SaveCommand;
}

public class DemoProvider:IServiceProvider { public object? GetService(Type type)=>System.Runtime.CompilerServices.RuntimeHelpers.GetUninitializedObject(type); }

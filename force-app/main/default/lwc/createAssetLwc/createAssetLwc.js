import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import Assetobj from '@salesforce/schema/Asset__c';
import masteritem from '@salesforce/apex/createAssetLwc_Controller.findsubCatconfig';
import getpicklistvalue from '@salesforce/apex/createAssetLwc_Controller.getPickListOptions';
import getlotFrmLP from '@salesforce/apex/createAssetLwc_Controller.findLotfromLotPackage';
import getparentAsset from '@salesforce/apex/createAssetLwc_Controller.ParentAssetDetail';
import getWFHPacageAsset from '@salesforce/apex/createAssetLwc_Controller.getWFHPackageAssets';
import createAsset from '@salesforce/apex/createAssetLwc_Controller.createRecord';
import checkAssetsno from '@salesforce/apex/createAssetLwc_Controller.isSerialNumberExist';
import deleterec from '@salesforce/apex/createAssetLwc_Controller.deleteassetapex';
import updatesn from '@salesforce/apex/createAssetLwc_Controller.updtSerialNumber';
import refreshlist from '@salesforce/apex/createAssetLwc_Controller.RefreshAssetlist';
import lpcomplete from '@salesforce/apex/createAssetLwc_Controller.lotpackage_complete';
import createconfirmation from '@salesforce/apex/createAssetLwc_Controller.createworkinsConfirmation'; 
import getgrplp from '@salesforce/apex/createAssetLwc_Controller.getgrplp'; 
import Retrieve_IT_detail from '@salesforce/apex/createAssetLwc_Controller.Retrieve_IT_details';
import get_loggedin_user from '@salesforce/apex/createAssetLwc_Controller.get_loggedin_user';
import get_supervisor from '@salesforce/apex/createAssetLwc_Controller.get_supervisor';
const actions = [
    { label: 'View', name: 'view' },
    { label: 'Edit', name: 'edit' }
  //  ,{ label: 'Delete', name: 'delete' }
];
const lock_fields =[
    {Id:'LockLocation',Name:'Lock Location'},
    {Id:'Lockpackage',Name:'Lock Package'}
]
const columns = [{
        label: 'Serial Number',
        fieldName: 'Serial_Number__c',
        type: 'text',
        sortable: true,
        editable: true
    },
    {
        label: 'Category Config',
        fieldName: 'Category_Name__c',
        type: 'text',
        sortable: true
    },
    {
        label: 'Lot Package',
        fieldName: 'Lot_Package_formula__c',
        type: 'text',
        sortable: true
    },
    {
        label: 'Lot',
        fieldName: 'Lot_No_Text__c',
        type: 'text',
        sortable: true
    },
    {
        label: 'Id',
        fieldName: 'Id',
        type: 'text',
        sortable: true
    },
    {
        type: 'action',
        typeAttributes: { rowActions: actions },
    }
];
const Backing_columns = [{
    label: 'Category Config',
    fieldName: 'Category',
    type: 'text',
    sortable: true,
    editable: true
},
{
    label: 'Manufacturer',
    fieldName: 'Manufacturer',
    type: 'text',
    sortable: true
},
{
    label: 'Master Item',
    fieldName: 'Master_item',
    type: 'text',
    sortable: true
}
];

const avgcolumns = [{
        label: 'Lot Package',
        fieldName: 'lotpack',
        type: 'text',
        sortable: true
    },
    {
        label: 'Lot',
        fieldName: 'lotnum',
        type: 'text',
        sortable: true
    },
    {
        label: 'Number of Asset',
        fieldName: 'No_Ast_Lp',
        type: 'text',
        sortable: true
    },
]
export default class CreateAssetLwc extends NavigationMixin(LightningElement) {
    Form_factor_values = [];
    selected_form_factor;
    clmns = avgcolumns
    columns = columns.filter(col => col.label !== 'Id');
    lock_field =lock_fields
    Backing_columns =Backing_columns
    Backing_records
    lot_p_no = ''
    lot_p_Id = ''
    AssetList = [];
    records = []
    saveDraftValues = [];
    noRecordsFound = true;
    assetid = [];
    dataFlag = true;
    picklistValues;
    error;
    categ_ids;
    attributes = false
    defects = false
    options = [];
    selectedOptions = ''
    defectoption = []
    MI_wrapper_result
    masteritem_id
    R2Stageoptions
    conditions_option
    destruction_option
    nextstage_option
    child_assets = false
    print_serialno = false
    stay_on_sn = false
    auto_gen_sn = false
    autogensndisabled = true
    lot_package_id
    lot_no
    lot_no_Id
    lot_recycled
    work_instruction
    acc_work_ins
    parent_asset_Id = ''
    sort_instruction_url
    disposition
    nextStage
    R2Stage
    Conditionval
    Reason4change
    Destruction_Override
    licenses
    Caddy = false
    Stand = false
    Handset = false
    quantitycheck = true
    datadest = false
    storage_capacity
    memory_gb
    cpu_quantity
    ast_quantity
    asset_tag
    asset_serial_no
    workfromhome
    WFH_Assets
    WFH_Assets_option
    locationId
    AssetList
    cpu_Model
    isaddon
    weight
    IssingleSerialadded = false
    isModalOpen = false
    categoryconfigname
    categoryconfigid
    showtoasttitle
    showtoastmessage
    showtoastvariant
    page = 1;
    items = [];
    startingRecord = 1;
    endingRecord = 0;
    pageSize = 6;
    totalRecountCount = 0;
    totalPage = 0;
    helptext = "Not confirmed"
    openmasteritem = false
    defect_field_required = false
    reqresonforchangefield = false
    lock_package = false;
    lock_location = false;
    show_supervisor = false;
    supervisor_value = '';
    supervisor_option=[];
    default_tab ='one'
    showNotification() {
        const evt = new ShowToastEvent({
            title: this.showtoasttitle,
            message: this.showtoastmessage,
            variant: this.showtoastvariant,
        });
        this.dispatchEvent(evt);
    }
    connectedCallback() {
        console.log('m onload');
        getpicklistvalue()
            .then(result => {
                console.log(' retreived result ', result)

                if (result.r2StatusOptions) {

                    // this.R2Stageoptions = getvalue(result.r2StatusOptions)
                    let r2StatusOption = [];
                    r2StatusOption.push({ label: '--- None ---', value: '--- None ---' });
                    for (let option of result.r2StatusOptions) {
                        r2StatusOption.push(option);
                    }
                    this.R2Stageoptions = r2StatusOption
                }
                if (result.conditionOptions) {
                    var conditionOption = [];
                    conditionOption.push({ label: '--- None ---', value: '--- None ---' });
                    for (let option of result.conditionOptions) {
                        conditionOption.push(option);
                    }
                    this.conditions_option = conditionOption
                }
                if (result.destructionOptions) {
                    var destructionOption = [];
                    destructionOption.push({ label: '--- None ---', value: '--- None ---' });
                    for (let option of result.destructionOptions) {
                        destructionOption.push(option);
                    }
                    this.destruction_option = destructionOption
                }
                if (result.assetStageOptions) {
                    let stageOptions = [];
                    stageOptions.push({ label: '--- None ---', value: '--- None ---' });
                    for (let option of result.assetStageOptions) {
                        let { value } = option;
                        if (value == "Testing And Data Destruction" || value == "Resale" ||
                            value == "Recycle" || value == "QC") {
                            stageOptions.push(option);
                        }
                    }
                    this.nextstage_option = stageOptions
                    console.log(' retreived result next ', stageOptions)
                }
                this.get_loggedin_user_details();
            })
            .catch(error => {
                console.log(' Error =>', error);
            })
    }
    itemsToFitler = [];
        
    handleCheck(event){ 
        console.log('12');
        let v = event.target.value;
    
        if (event.target.checked) {
            if(event.target.value=="Lock Package"){
                this.lock_package = !this.lock_package;
            } 
            if(event.target.value=="Lock Location"){
                this.lock_location = !this.lock_location;
            }
            this.itemsToFitler.push(v);
        } else {
            if(event.target.value=="Lock Package"){
                this.lock_package = !this.lock_package;
            } 
            if(event.target.value=="Lock Location"){
                this.lock_location = !this.lock_location;
            }
            const index = this.itemsToFitler.indexOf(v);
            if (index > -1) {
                this.itemsToFitler.splice(index, 1);
            }
        }
        console.log(this.itemsToFitler);
    }

    handleChange_value(event) {
        if (event.target.name === 'Condition') {
            this.Conditionval = event.detail.value
            this.setFieldAttributes()
        } else if (event.target.name === 'R2 Stage') {
            this.R2Stage = event.detail.value
        } else if (event.target.name === 'Next Stage') {
            this.nextStage = event.detail.value
            console.log('DD name', this.MI_wrapper_result.masterobj.Default_Disposition__c)
            console.log('nxt stage', this.nextStage);
            
            if (this.MI_wrapper_result.masterobj.Default_Disposition__c != 'Recycle' && this.nextStage == 'Recycle') {
                this.defect_field_required = true;
                this.reqresonforchangefield = false;
                this.reson4ch = false
            } else {
                this.defect_field_required = false;

            }
            this.setFieldAttributes()
            console.log('this.reson4ch ',this.reson4ch);
            console.log('this.Showresonforchangefield ',this.Showresonforchangefield);
            console.log('loggin_user ',this.loggin_user);
            this.supervisor_value =  this.loggin_user;
            console.log('this.loggin_user ',this.loggin_user);
            if(this.reson4ch == true && this.Showresonforchangefield == false){
                this.show_supervisor = true;  
            }else{
                this.show_supervisor = false;  
            }
        } else if (event.target.name === 'Destruction Override') {
            this.Destruction_Override = event.detail.value
        } else if (event.target.name === 'Disposition') {
            this.setFieldAttributes()
        } else if (event.target.name === 'insmemory') {
            this.memory_gb = event.detail.value
        } else if (event.target.name === 'insstorage') {
            this.storage_capacity = event.detail.value
        } else if (event.target.name === 'addons') {
            this.isaddon = event.detail.value
        } else if (event.target.name === 'inscpuquantity') {
            this.cpu_quantity = event.detail.value
        } else if (event.target.name === 'weight') {
            this.weight = event.detail.value
        }else if (event.target.name === 'Supervisor') {
            this.supervisor_value = event.detail.value
            console.log('supervisor_value',this.supervisor_value);
        }else if (event.target.name === 'Form Factor') {
            this.selected_form_factor = event.detail.value
            console.log('supervisor_value',this.supervisor_value);
        }
    }
    handleCheckChanges(event) {
        if (event.target.name === 'Child Asset') {
            this.child_assets = !this.child_assets;
            console.log(this.child_assets)
        } else if (event.target.name === 'Lock Package') {
            this.lock_package = !this.lock_package;
        }else if (event.target.name === 'Lock Location') {
            this.lock_location = !this.lock_location;
        }
         else if (event.target.name === 'printon') {
            this.print_serialno = !this.print_serialno;
        } else if (event.target.name === 'Caddy') {
            this.Caddy = !this.Caddy;
        } else if (event.target.name === 'Licenses') {
            this.licenses = !this.licenses;
        } else if (event.target.name === 'stayon') {
            this.stay_on_sn = !this.stay_on_sn;
        } else if (event.target.name === 'Handset') {
            this.Handset = !this.Handset;
        } else if (event.target.name === 'Stand') {
            this.Stand = !this.Stand;
        } else if (event.target.name === 'autogen') {
            this.auto_gen_sn = !this.auto_gen_sn
            this.quantitycheck = !this.quantitycheck
            this.ast_quantity = 1
        } else if (event.target.name === 'Quantity') {
            this.ast_quantity = event.detail.value
            console.log(this.ast_quantity);
        } else if (event.target.name === 'WFH Assets') {
            this.WFH_Assets = event.detail.value
            console.log(this.WFH_Assets);
        } else if (event.target.name === 'Asset Tag') {
            this.asset_tag = event.detail.value
            console.log(this.asset_tag);
        }
    }
    selectCpu(event) {
        this.cpu_Model = event.detail;

    }

    parent_ast_no = ''
    locationname = ''
    cleariconloc = false
    cleariconparent = false
    selectMasterItem(event) {
        console.log('this.lock_location ',this.lock_location,' this.lock_package ',this.lock_package);
        if(this.lock_location && !this.lock_package){
            console.log(this.lock_location,'this.lock_location ' );
            this.autogensndisabled = true
            this.work_instruction = ''
            this.acc_work_ins = ''
            this.auto_gen_sn = false
            this.asset_serial_no = ''
            this.ast_quantity = 1
            this.asset_tag = ''
            this.Conditionval = 'Used'
            this.parent_ast_no = ''
            this.parent_asset_Id = ''
            this.cleariconflag = false
            this.cleariconloc = false
            this.cleariconparent = false
            this.WFH_Assets = ''
            this.nextStage = ''
            this.show_supervisor = false
            this.supervisor_value = ''
            this.lot_p_no = ''
            this.lot_no = ''
            this.lot_package_id = ''
            
        }
        if(!this.lock_location && this.lock_package){
            console.log(this.lock_package,'this.lock_package ' );
            this.autogensndisabled = true
            this.work_instruction = ''
            this.acc_work_ins = ''
            this.auto_gen_sn = false
            this.asset_serial_no = ''
            this.ast_quantity = 1
            this.asset_tag = ''
            this.Conditionval = 'Used'
            this.parent_ast_no = ''
            this.parent_asset_Id = ''
            this.cleariconflag = false
            this.cleariconloc = false
            this.cleariconparent = false
            this.WFH_Assets = ''
            this.nextStage = ''
            this.show_supervisor = false
            this.supervisor_value = ''
            this.locationId = ''
            this.locationname = ''
        }
        if(this.lock_location && this.lock_package){
            console.log(this.lock_package,'this.lock_package both true' );
            this.autogensndisabled = true
            this.work_instruction = ''
            this.acc_work_ins = ''
            this.auto_gen_sn = false
            this.asset_serial_no = ''
            this.ast_quantity = 1
            this.asset_tag = ''
            this.Conditionval = 'Used'
            this.parent_ast_no = ''
            this.parent_asset_Id = ''
            this.cleariconflag = false
            this.cleariconloc = false
            this.cleariconparent = false
            this.WFH_Assets = ''
            this.nextStage = ''
            this.show_supervisor = false
            this.supervisor_value = ''
        }
        if (this.child_assets) {
            this.auto_gen_sn = false
            this.asset_serial_no = ''
            this.ast_quantity = 1
            this.asset_tag = ''
            this.locationId = ''
            this.Conditionval = 'Used'
            this.locationname = ''
            this.cleariconloc = false
            this.autogensndisabled = true


        } else if(!this.lock_location && this.lock_package && this.child_assets) {
            console.log('in else')
            this.autogensndisabled = true
            this.work_instruction = ''
            this.acc_work_ins = ''
            this.auto_gen_sn = false
            this.asset_serial_no = ''
            this.ast_quantity = 1
            this.asset_tag = ''
            this.locationId = ''
            this.Conditionval = 'Used'
            this.lot_p_no = ''
            this.lot_no = ''
            this.lot_package_id = ''
            this.parent_ast_no = ''
            this.parent_asset_Id = ''
            this.locationname = ''
            this.cleariconflag = false
            this.cleariconloc = false
            this.cleariconparent = false
            this.WFH_Assets = ''
            this.nextStage = ''
            this.show_supervisor = false
            this.supervisor_value = ''
        }
        console.log('kjkjkjkjkj', this.masteritemid);
        var masterid;
        if (this.masteritemid) {
            console.log('hjhjhjh');
            masterid = this.masteritemid
            console.log(masterid);
        } else {
            masterid = event.detail.recordId;
        }
        this.masteritem_id = masterid
        masteritem({ MIRecordId: masterid })
            .then(result => {
                console.log('result aaya result aaya  ', result);
                 let local_form_options = []
                this.attributes = true
                this.MI_wrapper_result = result
                console.log('category',this.MI_wrapper_result.categoryObj.Name);
               if(this.MI_wrapper_result.categoryObj.Name == 'PC - Desktop'){
                for (let option of result.FormfactorOptions) {
                    local_form_options.push(option);
                    console.log('loop on');
                }
                this.Form_factor_values = local_form_options
               }
                
                if (this.MI_wrapper_result.categoryObj.Bulk_Add__c) {
                    this.autogensndisabled = false
                }
                this.categoryconfigname = this.MI_wrapper_result.categoryObj.Name;
                this.categoryconfigid = this.MI_wrapper_result.categoryObj.Id;
                this.sort_instruction_url =this.MI_wrapper_result.categoryObj.Sort_Instructions__c;
                this.masteritemid = ''
                this.show_supervisor = false
                this.supervisor_value = ''
                    //      this.nextStage = '';
                this.getmasteritemdetails();
                this.getpicklistval();
            })
            .catch(error => {

            })

    }

    getpicklistval() {
        let optionsVar = [];
        if (this.MI_wrapper_result.categoryDefectOptions.length > 0) {
            this.defects = true
        } else {
            this.defects = false
        }
        this.MI_wrapper_result.categoryDefectOptions.forEach(eachRecord => {
            optionsVar.push({ value: eachRecord.value, label: eachRecord.label });
        });

        this.options = optionsVar;
    }
    getmasteritemdetails() {
        console.log('master_item', this.MI_wrapper_result.masterobj)
        this.disposition = this.MI_wrapper_result.masterobj.Default_Disposition__c
        this.datadest = this.MI_wrapper_result.masterobj.Data_Destruction__c
        if (this.MI_wrapper_result.masterobj.Default_Disposition__c == "Resale" || this.MI_wrapper_result.masterobj.Default_Disposition__c == "QC") {
            this.nextStage = "QC";
            // component.set("v.nextstageValue", "Testing And Data Destruction");
            // component.find('ddNextstage').set('v.value', "Testing And Data Destruction");
        }
        if (this.MI_wrapper_result.masterobj.Default_Disposition__c == "Recycle") {
            this.nextStage = "Recycle";
            this.reson4ch = false
                // component.set("v.nextstageValue", "Recycle");
                // component.find('ddNextstage').set('v.value', "Recycle");
        }
        if (this.MI_wrapper_result.masterobj.Default_Disposition__c == "Wrong Part No") {
            // component.set("v.backGroundColour", "changebackground");
            // console.log("here " + component.get("v.backGroundColour"));
        }
    }
    fromparentast = true
    backingFilter
    show_both =false
    show_bid =false
    show_work =false
    show_data_table_bidding =false
    selectLotPackage(event) {
        console.log('i m in lot package');
        this.work_instruction = ''
        this.acc_work_ins = ''


        if (this.fromparentast) {
            this.lot_package_id = null
        }
        if (this.lot_package_id == null) {
            this.lot_package_id = event.detail.recordId
            this.lot_p_no = event.detail.fieldValue
            this.cleariconflag = true
        }
       
        getlotFrmLP({ LPackagerecordID: this.lot_package_id }).then(result => {
            console.log('11111', result);
            this.lot_no = result.LotName
            this.lot_no_Id = result.LotId
         //   this.Open_backingList =!this.Open_backingList;
            this.isModalOpen = result.ModalOpen
            this.lot_recycled = result.LotRecycle
            this.isModalOpen = result.ModalOpen
            this.show_both =result.show_both
            if(this.show_both){
                this.show_bid = false
            }else{
            this.show_bid =result.show_bid
            }
            if(result.show_bid){
                this.show_data_table_bidding =true
            }else{
                this.show_data_table_bidding =false
            }
            if(!this.show_data_table_bidding && !this.isModalOpen){
                this.Open_backingList =false
            }else{
                this.Open_backingList =true
            }
            this.default_tab ='four'
            this.isModalOpen = result.ModalOpen
            this.Backing_records = result.backing_list
            this.backingFilter = result.backing_list
            if (this.isModalOpen == false) {
                this.helptext = "Confirmed"
            }
            console.log('lot id--', this.lot_no_Id)
            if (result.work_instruction) {
                this.work_instruction = result.work_instruction
            } else {
                this.helptext = "Not Confirmed"
            }
            if (result.Acc_work_instruction) {
                this.acc_work_ins = result.Acc_work_instruction
            }
            this.workfromhome = result.iswfhlot
            if (this.workfromhome) {
                this.getwfhast();
            }
            this.fromparentast = true
            this.template.querySelector("c-lwc-lookup-reusable").handleOnKeyPress();
        }).catch(error => {
            console.log(JSON.stringify(error));
        });
    }
    getwfhast(event) {
        console.log('1121212121212121');
        this.WFH_Assets_option = ''
        getWFHPacageAsset({
                LPackagerecordID: this.lot_package_id
            })
            .then(result => {
                var wfhassetsItem = result
                console.log('wfhassetsItem--' + wfhassetsItem);
                let options = [];
                for (var key in result) {
                    options.push({ label: result[key].Product_Type__c + ' | ' + result[key].Model__c + ' | ' + result[key].SerialNumber__c, value: result[key].Id });
                }
                this.WFH_Assets_option = options
                if (wfhassetsItem.length == 0) {
                    this.WFH_Assets = ''
                }
            })
            .catch(error => {
                console.log(JSON.stringify(error));
            })
    }
    cleariconflag = false
    select_parent_Asset(event) {
        this.cleariconflag = false
        console.log('i m in lot package');
        this.parent_asset_Id = event.detail.recordId
        this.parent_ast_no = event.detail.fieldValue
        this.cleariconparent = true
        getparentAsset({ assetRecordId: this.parent_asset_Id }).then(result => {
            console.log('11111', result);
            this.lot_package_id = result.Lot_Package
            this.lot_p_no = result.Lot_Packagename
            this.cleariconflag = true
            this.fromparentast = false
            console.log('11111', result.Name);
            this.selectLotPackage();
        }).catch(error => {
            console.log(JSON.stringify(error));
        });
    }
    unselectParent(event){
        this.parent_asset_Id = event.detail.recordId
        this.parent_ast_no = event.detail.fieldValue
        if(this.lock_package==false){
        this.lot_package_id = ""
        this.lot_p_no = ""
        this.lot_no=""
        }
        console.log('this.parent_asset_Id',this.parent_asset_Id);
    }
    select_location(event) {
        this.locationId = event.detail.recordId
        this.locationname = event.detail.fieldValue
        this.cleariconloc = true
    }
    handleChange(event) {
        var selectedOption = event.detail.value;
        this.defectoption = selectedOption

        console.log(JSON.stringify(selectedOption));
        let res = selectedOption.toString()
        if (res) {
            this.selectedOptions = res
        } else {
            this.selectedOptions = ''
        }
        console.log('111', res);
    }
    handleAstSn(event) {
        this.asset_serial_no = event.detail.value
        console.log(' ast sn', this.asset_serial_no)
    }
    handle_crate_ast_enter(event) {

        if (event.which == 13) {
            var MIRecordId = this.masteritem_id
            var varwfhassets = this.WFH_Assets
            var wfhassetsId = '';
            var selectedRecordIdofLocation = this.locationId
            var selectedRecordIdofLot = this.lot_package_id
            var picklistNextstage = this.nextStage
            var DefaultDispositionName = this.MI_wrapper_result.masterobj.Default_Disposition__c
            var reasonForChange = this.Reason4change
            console.log('11111')
            if (MIRecordId) {
                console.log('11112')
                if (selectedRecordIdofLocation) {
                    console.log('11113')
                    if (selectedRecordIdofLot) {
                        console.log('11114')
                        var serialNo = this.asset_serial_no
                        var autogenerateSerialNo = this.auto_gen_sn
                        var IsworkfromHome = this.workfromhome
                        console.log('defect required', this.defect_field_required);
                        console.log('defect option', this.defectoption);
                        if ((this.defect_field_required == true && this.defectoption.length != 0) || this.defect_field_required == false) {



                            if (varwfhassets) {
                                wfhassetsId = this.WFH_Assets
                                console.log('11115')
                            }

                            if (((!serialNo) || serialNo == '') && !autogenerateSerialNo) {
                                console.log('11116')
                                this.showtoasttitle = 'Error'
                                this.showtoastmessage = 'Please Enter Serial Number'
                                this.showtoastvariant = 'error'
                                this.showNotification()
                                    // alert("Please Enter Serial Number")
                            } else if (wfhassetsId == '' && IsworkfromHome == true) {
                                console.log('11117')
                                this.showtoasttitle = 'Error'
                                this.showtoastmessage = 'Please Select WFH Assets!'
                                this.showtoastvariant = 'error'
                                this.showNotification()
                                    // alert("Please Select WFH Assets!");
                                return;
                            } else {
                                console.log('11118')
                                if (this.stay_on_sn == true) {
                                    console.log('11119')
                                    let fieldToFocus = this.template.querySelector('[data-element="SnNo"]');
                                    if (fieldToFocus) {
                                        fieldToFocus.focus();
                                    }
                                } else {
                                    console.log('11120')
                                    let fieldToFocus = this.template.querySelector('[data-element="asttag"]');
                                    if (fieldToFocus) {
                                        fieldToFocus.focus();
                                    }
                                    // component.find("AssetTag").focus();
                                }
                                if (autogenerateSerialNo) {
                                    console.log('11121')
                                    this.createAssest();
                                } else {
                                    console.log('11122')
                                    this.checkForSerialNumber();
                                }
                            }
                        } else {

                            this.showtoasttitle = 'Error'
                            this.showtoastmessage = 'Please Select Defect'
                            this.showtoastvariant = 'error'
                            this.showNotification()
                        }
                    } else {
                        console.log('11123')
                        this.showtoasttitle = 'Error'
                        this.showtoastmessage = 'Please Select Lot Package'
                        this.showtoastvariant = 'error'
                        this.showNotification()
                            //  alert("Please Select Lot Package");
                    }
                } else {
                    console.log('11124')
                    this.showtoasttitle = 'Error'
                    this.showtoastmessage = 'Please Select Location'
                    this.showtoastvariant = 'error'
                    this.showNotification()
                        //  alert("Please Select Location");
                }

            } else {
                console.log('11125')
                this.showtoasttitle = 'Error'
                this.showtoastmessage = 'Please Select Master Item'
                this.showtoastvariant = 'error'
                this.showNotification()
                    //   alert("Please Select Master Item");
            }
        }
    }
    autogeneratesingleasset(event) {
        var MIRecordId = this.masteritem_id
        var varwfhassets = this.WFH_Assets
        var wfhassetsId = '';
        this.IssingleSerialadded = true;
        var selectedRecordIdofLocation = this.locationId
        var selectedRecordIdofLot = this.lot_package_id
        var picklistNextstage = this.nextStage
        var DefaultDispositionName = this.MI_wrapper_result.masterobj.Default_Disposition__c
        var reasonForChange = this.Reason4change

        if (MIRecordId) {
            if (MIRecordId) {
                if (selectedRecordIdofLocation) {
                    if (selectedRecordIdofLot) {

                        var serialNo = this.asset_serial_no
                        var autogenerateSerialNo = this.auto_gen_sn
                        var IsworkfromHome = this.workfromhome

                        if (varwfhassets) {
                            wfhassetsId = this.WFH_Assets
                        } else if (wfhassetsId == '' && IsworkfromHome == true) {
                            this.showtoasttitle = 'Error'
                            this.showtoastmessage = 'Please Select WFH Assets!'
                            this.showtoastvariant = 'error'
                            this.showNotification()
                                // alert("Please Select WFH Assets!");
                            return;
                        } else {
                            // alert('frrf');
                            // helper.createAssest(component,event,helper);
                            if (autogenerateSerialNo) {
                                this.createAssest();
                            } else {
                                this.checkForSerialNumber();
                            }
                            // component.find("AssetTag").focus();

                        }


                    } else {
                        this.showtoasttitle = 'Error'
                        this.showtoastmessage = 'Please Select Lot Package'
                        this.showtoastvariant = 'error'
                        this.showNotification()
                            //  alert("Please Select Lot Package");
                    }
                } else {
                    this.showtoasttitle = 'Error'
                    this.showtoastmessage = 'Please Select Location'
                    this.showtoastvariant = 'error'
                    this.showNotification()
                        //  alert("Please Select Location");
                }

            } else {
                this.showtoasttitle = 'Error'
                this.showtoastmessage = 'Please Select Master Item'
                this.showtoastvariant = 'error'
                this.showNotification()
                    //  alert("Please Select Master Item");
            }
        } else {
            this.showtoasttitle = 'Error'
            this.showtoastmessage = 'This Master Item has wrong Part No.'
            this.showtoastvariant = 'error'
            this.showNotification()
                // alert("This Master Item has wrong Part No.");
        }

    }
    isValidAsset
    createAssest(event) {
        // var allValid = component.find('input-field').reduce(function(validSoFar, inputCmp) {
        //     inputCmp.showHelpMessageIfInvalid();
        //     return validSoFar && inputCmp.get('v.validity').valid;
        // }, true);
        // if (!allValid) {
        //     return;
        // }
        var picklistNextstage = this.nextStage
        console.log('ss1122')
            //this.vaildateAssetRecord();
        console.log('ss1144')
            // if (!this.isValidAsset) {
            //     return;
            // }
        if (picklistNextstage == '' || picklistNextstage == undefined) {
            picklistNextstage = this.MI_wrapper_result.masterobj.Default_Disposition__c
        }
        console.log('ss1133')
        var getprintonserialno = this.print_serialno
        var getManufacturePicklist = this.MI_wrapper_result.masterobj.Manufacturers__c
        var DefaultDispositionName = this.MI_wrapper_result.masterobj.Default_Disposition__c
        var selectedRecordIdofLot = this.lot_package_id
        var selectedRecordIdofParentAst = this.parent_asset_Id
        var masterid = this.masteritem_id

        var quantity
        if (this.ast_quantity) {
            quantity = this.ast_quantity
        } else {
            quantity = 1
        }
        var assetIds = []
        if (this.AssetList) {
            assetIds = this.AssetList
        }
        var selectedRecordIdofLocation = this.locationId
        console.log('ss1144')
        if (!this.WFH_Assets) {
            var wfhassetsId = this.WFH_Assets
        } else {
            var wfhassetsId = '';
        }
        var IsworkfromHome = this.workfromhome
        var LotReturnfromLPackage = this.lot_no_Id
        var Reasonforchange2 = this.Reason4change
        console.log('ss1155', LotReturnfromLPackage)
        var assets = {
            Conditionval: this.Conditionval,
            // R2Stage: this.R2Stage,
            Reason4change: this.Reason4change,
            //   Destruction_Override: this.Destruction_Override,
            Defects: this.selectedOptions,
            licenses: this.licenses,
            Caddy: this.Caddy,
            Stand: this.Stand,
            Handset: this.Handset,
            memory_gb: this.memory_gb,
            storage_capacity: this.storage_capacity,
            isaddon: this.isaddon,
            cpu_quantity: this.cpu_quantity,
            asset_tag: this.asset_tag,
            serialno: this.asset_serial_no,
            weight: this.weight
        }
        console.log('ss1166', assets)
        var asset = JSON.stringify(assets);
        console.log('ss1166', asset)
        console.log('supervisor', this.supervisor_value)
        createAsset({
            "assset": asset,
            "Reasonforchange2": Reasonforchange2,
            "picklistNextstage": picklistNextstage,
            "selectedRecordIdofLocation": selectedRecordIdofLocation,
            "DefaultDispositionName": DefaultDispositionName,
            "getManufacturePicklist": getManufacturePicklist,
            "selectedRecordIdofLot": selectedRecordIdofLot,
            "selectedRecordId": masterid,
            "AssetIDSet": assetIds,
            "quantity": quantity,
            "LotReturnfromLPackage": LotReturnfromLPackage,
            "selectedRecordIdofParentAst": selectedRecordIdofParentAst,
            "CpuModelId": this.cpu_Model,
            "singleasset": this.IssingleSerialadded,
            "supervisorId":this.supervisor_value,
            "form_factor":this.selected_form_factor
        }).then(result => {
            console.log('create then');
            console.log('asset', result);

            this.showtoasttitle = 'Success'
            this.showtoastmessage = 'Asset Created'
            this.showtoastvariant = 'success'
            this.showNotification()
                // alert('Asset Created')
            this.AssetList = result
            this.items = result;
            this.totalRecountCount = result.length;
            this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
            this.records = this.items.slice(0, this.pageSize);
            this.endingRecord = this.pageSize;
            this.selectedOptions = 'none'
            this.defectoption = []
            this.asset_tag = ''
            this.asset_serial_no = ''
            this.show_supervisor = false;
            var assettids = result
            var lastIndex = assettids.length
            var astid = assettids[lastIndex - 1].Id
            console.log('sssssss', astid);
            if (getprintonserialno) {
                window.open('/apex/PrintBarcodes?assetIds=' + astid);
            }
 
        }).catch(error => {
            console.log('create catch');
            console.log(JSON.stringify(error));
        });

    }

    vaildateAssetRecord(event) {
        if (this.MI_wrapper_result.Data_Destruction__c) {
            console.log('asset', Conditionval);
            if (Conditionval == "Used") {
                console.log('asset', nextStage);
                if (nextStage == "Recycle") {
                    if (this.MI_wrapper_result.Category__c == 'Component' && this.MI_wrapper_result.Subcategory__c == ('Hard Drive')) {
                        this.showtoasttitle = 'Error'
                        this.showtoastmessage = 'Hard Drive cannot be recycled directly'
                        this.showtoastvariant = 'error'
                        this.showNotification()
                            // alert("Hard Drive cannot be recycled directly", "error")
                        this.isValidAsset = false
                    }
                }
            }
        }
        console.log('111000')
        if (Conditionval == "New" && nextStage == "Recycle") {
            this.showtoasttitle = 'Error'
            this.showtoastmessage = 'New asset cannot be recycled'
            this.showtoastvariant = 'error'
            this.showNotification()
                // alert("New asset cannot be recycled", "error");
            this.isValidAsset = false
        }
        this.isValidAsset = true
    }
    checkForSerialNumber(event) {
        // var Assets = component.get("v.AssetOBJ");
        var MIRecordId = this.masteritem_id
        var selectedRecordIdofLocation = this.locationId
        var sno = this.asset_serial_no

        checkAssetsno({
            "masterItemId": MIRecordId,
            "locationId": selectedRecordIdofLocation,
            "serialNo": sno
        }).then(result => {
            console.log('11111', result);
            if (!result) {
                this.createAssest();
            } else {
                this.showtoasttitle = 'Error'
                this.showtoastmessage = 'Serial number already exists'
                this.showtoastvariant = 'error'
                this.showNotification()
                    // alert('Serial number already exists', 'error');
            }
        }).catch(error => {
            console.log(JSON.stringify(error));
            var errors = action.getError();
            if (errors) {
                if (errors[0] && errors[0].message) {
                    this.showtoasttitle = 'Error'
                    this.showtoastmessage = errors[0].message
                    this.showtoastvariant = 'error'
                    this.showNotification()
                        //alert(errors[0].message);
                }
            }
        })
    }
    recordPageUrl;
    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        var astids = this.AssetList
        var setastids
        for (let i = 0; i < this.AssetList.length; i++) {
            setastids = this.AssetList[i].Id
        }

        switch (actionName) {
            case 'view':
                console.log('url--  ', row.Id)
                this[NavigationMixin.GenerateUrl]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: row.Id,
                        actionName: 'view',
                    },
                }).then(generatedUrl => {
                    this.recordPageUrl = generatedUrl;
                    window.open(generatedUrl);
                    console.log('url--  ', generatedUrl);
                });
                break;
            case 'edit':
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: row.Id,
                        objectApiName: 'Asset__c',
                        actionName: 'edit'
                    }
                });
                break;
            case 'delete':
                deleterec({
                    assetId: row.Id,
                }).then(result => {
                    console.log('11111', result);
                    var ast = this.AssetList
                    var astlist = []
                    for (let i = 0; i < this.AssetList.length; i++) {
                        if (this.AssetList[i].Id != result)
                            astlist.push(this.AssetList[i])
                    }
                    console.log(astlist)
                    this.AssetList = astlist
                }).catch(error => {
                    console.log(JSON.stringify(error));
                })
                break;
            default:
        }
    }
    selectedAsset2Prnt
    datatableselection(event) {
        const manuallselect = event.detail.selectedRows
        var rowsselect = [];
        var i
        for (i = 0; i < manuallselect.length; i++) {
            rowsselect.push(manuallselect[i].Id)
            console.log(rowsselect)
        }
        this.selectedAsset2Prnt = rowsselect
        console.log(rowsselect);
        console.log(JSON.stringify(manuallselect));
        console.log('Ast_Id -- ', this.selectedAsset2Prnt);

    }
    updateAsset(event) {
        this.saveDraftValues = event.detail.draftValues;
        const recordInputs = this.saveDraftValues.slice().map(draft => {
            const fields = Object.assign({}, draft);
            return fields;
        });
        console.log('12121');
        console.log('11111', recordInputs)
        updatesn({
            astlist: recordInputs
        }).then(res => {
            console.log(res)
            this.saveDraftValues = [];
            refreshlist({
                astlist: this.AssetList
            }).then(result => {
                console.log(result)
                this.AssetList = result
            }).catch(error => {
                console.log(error)
            })

        }).catch(error => {
            console.log(error)
        }).finally(() => {
            this.saveDraftValues = [];
        });
    }
    complete_Lot_package() {
        lpcomplete({
            lotpackage_id: this.lot_package_id
        }).then(result => {
            console.log(result)
            this.showtoasttitle = 'Success'
            this.showtoastmessage = 'Lot Package Completed'
            this.showtoastvariant = 'success'
            this.showNotification()
            this.lot_p_no = ''
            this.lot_no = ''
            this.lot_package_id = ''
            this.cleariconflag = false
                // alert('Lot Package Completed')
        }).catch(error => {
            console.log(error)
        })
    }
    PrintAll(event) {
        //alert('print All Barcode scanner');
        var selectedContacts = [];
        var checkvalue = this.selectedAsset2Prnt
            // alert('checkvalue   ::'+checkvalue);
        if (checkvalue) {
            if (!Array.isArray(checkvalue)) {
                if (checkvalue) {
                    selectedContacts.push(checkvalue);
                }
            } else {
                for (var i = 0; i < checkvalue.length; i++) {
                    if (checkvalue[i]) {
                        selectedContacts.push(checkvalue[i]);
                    }
                }
            }
        }

        var checkedIds = selectedContacts.toString();

        if (checkedIds === "") {
            this.showtoasttitle = 'Error'
            this.showtoastmessage = 'Please Select Asset(s) to print barcode!'
            this.showtoastvariant = 'error'
            this.showNotification()
                // alert("Please Select Asset(s) to print barcode!");
            return;
        }

        console.log('checkedIds', checkedIds)
        console.log('selectedContacts.toString()', selectedContacts.toString())
        window.open('/apex/PrintBarcodes?assetIds=' + selectedContacts.toString());
    }
    opensortins(){
        window.open('/apex/category_sort_instruction?categoryid=' +  this.categoryconfigid); 
    }
    Showresonforchangefield = true

    isR2StatusRequired
    isDestructionRequired
    reasonvalidity
    reson4ch = true
    openmaster() {
        this.openmasteritem = true
    }
    setFieldAttributes() {
        if (this.MI_wrapper_result.masterobj.Default_Disposition__c) {
            if (this.Conditionval == "Used") {
                if (this.nextStage == "Resale") {
                    this.isR2StatusRequired = false
                    this.R2Stage = 'R2 Ready For Repair'
                    this.isDestructionRequired = true
                } else if (this.nextStage == "Recycle") {
                    this.isR2StatusRequired = false
                    this.R2Stage = '--None--'
                    this.isDestructionRequired = false
                } else if (this.nextStage == "Testing And Data Destruction") {
                    this.isR2StatusRequired = false
                    this.R2Stage = 'R2 Ready For Repair'
                    this.isDestructionRequired = false
                }
            } else if (this.Conditionval == "New") {
                if (this.nextStage == "Resale") {
                    this.isR2StatusRequired = false
                    this.isDestructionRequired = false
                } else if (this.nextStage == "Recycle") {
                    this.isR2StatusRequired = false
                    this.isDestructionRequired = false
                } else if (this.nextStage == "Testing And Data Destruction") {
                    this.isR2StatusRequired = false
                    this.isDestructionRequired = false
                }
            }
        } else {
            if (this.Conditionval == "Used") {
                if (this.nextStage == "Resale") {
                    this.isR2StatusRequired = false
                    this.R2Stage = 'R2 Ready For Repair'
                    this.isDestructionRequired = false
                } else if (this.nextStage == "Recycle") {
                    this.isR2StatusRequired = false
                    this.R2Stage = '--None--'
                    this.isDestructionRequired = false
                } else if (this.nextStage == "Testing And Data Destruction") {
                    this.isR2StatusRequired = false
                    this.R2Stage = 'R2 Ready For Repair'
                    this.isDestructionRequired = false
                }
            } else if (this.Conditionval == "New") {
                if (this.nextStage == "Resale") {
                    this.isR2StatusRequired = false
                    this.isDestructionRequired = false
                } else if (this.nextStage == "Recycle") {
                    this.isR2StatusRequired = false
                    this.isDestructionRequired = false
                } else if (this.nextStage == "Testing And Data Destruction") {
                    this.isR2StatusRequired = false
                    this.isDestructionRequired = false
                }
            }
        }
        if (this.nextStage == this.MI_wrapper_result.masterobj.Default_Disposition__c) {

            this.Showresonforchangefield = true
            this.reqresonforchangefield = false
            this.reasonvalidity = null
            this.reson4ch = false
        } else if (this.MI_wrapper_result.masterobj.Default_Disposition__c != "Part Harvest - Recycle" &&
            this.MI_wrapper_result.masterobj.Default_Disposition__c != "Part Harvest - Resale") {
            if (this.reqresonforchangefield === false &&
                this.reson4ch === false && this.nextStage == 'Recycle') {
                console.log('reason for change skip')
            } else {
                this.reson4ch = true
                this.Showresonforchangefield = false
                this.reqresonforchangefield = true
                
            }
        }
    }

    closeModal() {
        // to close modal set isModalOpen tarck value as false
        this.isModalOpen = false;
        this.grpbylotpackage = false

    }
    submitDetails() {
        createconfirmation({
            lotpackage: this.lot_package_id
        }).then(result => {
            this.isModalOpen = false;
            this.show_both= false;
            this.show_bid =true;
            if(!this.show_data_table_bidding){
            this.Open_backingList =false
            }
            this.helptext = "Confirmed"
        }).catch(error => {
            console.log(error)
        })

    }
    openastlist = false
    AssetListModal(event) {
        this.openastlist = !this.openastlist
    }
    closeAssetlist() {
        this.openastlist = !this.openastlist
    }
    searchDataTable(event) {
        var searchString = event.target.value.toUpperCase();
        var allRecords = this.items;
        var searchResults = [];
        var i;
        console.log('searchString', searchString);
        for (i = 0; i < allRecords.length; i++) {
            console.log('i== ', i);
            console.log('forloop', allRecords[i].Serial_Number__c);
            if ((allRecords[i].Serial_Number__c) && (allRecords[i].Serial_Number__c.toUpperCase().includes(searchString)) ||
                (allRecords[i].Lot_No_Text__c) && (allRecords[i].Lot_No_Text__c.toUpperCase().includes(searchString)) ||
                (allRecords[i].Lot_Package_formula__c) && (allRecords[i].Lot_Package_formula__c.toUpperCase().includes(searchString))) {
                searchResults.push(allRecords[i]);
                console.log('111', allRecords[i].Serial_Number__c);
            }
        }
        this.totalRecountCount = searchResults.length;
        this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
        this.records = searchResults.slice(0, this.pageSize);
        this.endingRecord = this.pageSize;
    }
    
    previousHandler() {
        if (this.page > 1) {
            this.page = this.page - 1; //decrease page by 1
            this.displayRecordPerPage(this.page);
        }
    }

    //clicking on next button this method will be called
    nextHandler() {
        if ((this.page < this.totalPage) && this.page !== this.totalPage) {
            this.page = this.page + 1; //increase page by 1
            this.displayRecordPerPage(this.page);
        }
    }
    displayRecordPerPage(page) {

        this.startingRecord = ((page - 1) * this.pageSize);
        this.endingRecord = (this.pageSize * page);

        this.endingRecord = (this.endingRecord > this.totalRecountCount) ?
            this.totalRecountCount : this.endingRecord;
        this.records = this.items.slice(this.startingRecord, this.endingRecord);
        this.startingRecord = this.startingRecord + 1;
    }
    masteritemname = ''
    masteritemid = ''
    cleariconmaster
    savemasteritem(event) {
        console.log('inside save master item');
        let mastern = event.detail.recordname
        console.log('inside s 1317',mastern);
        let master = mastern.replace(/\"/g, "");
        let masteri = event.detail.recordid
        console.log('inside s 13200');
        let masterid = masteri.replace(/\"/g, "");
        this.openmasteritem = event.detail.masterclose
        console.log('inside s 1323');
        this.masteritemname = master
        this.masteritemid = masterid
        console.log('inside save master item at 1326');
        this.masteritemid = event.detail.recordid
        console.log('masteritemid ',this.masteritemid);    
        this.cleariconmaster = true
        this.selectMasterItem()


    }
    closemasteritem(event) {
        console.log('close master');
        this.openmasteritem = event.detail.masterclose
    }
    grpbylotpackage = false
    grpbylp(event) {
        console.log('asset-- ', this.AssetList);
        getgrplp({
            asset: this.AssetList
        }).then(result => {
            this.astgrpbylp = result
            this.grpbylotpackage = true
        }).catch(error => {
            console.log('error', error)
        })


    }
    handle_Retrieve_It(event) {
        var tracking_code = event.target.value;
        console.log('tracking_code ', tracking_code);
        if (event.which == 13) {

            Retrieve_IT_detail({
                tracking_num: tracking_code
            }).then(result => {
                this.lot_package_id = result[0].Id
                this.lot_p_no = result[0].Name
                this.cleariconflag = true
                this.fromparentast = false
                this.selectLotPackage();
                console.log('result ', result);
            }).catch(error => {
                console.log('error', error)
            })
        }

    }
      get_supervisor_details(){
        get_supervisor()
        .then(result => {
            var supervisor_array = []
            var i=0;
            console.log('user list ', result);
            for(i=0;i<result.length;i++){
                supervisor_array.push({ label:result[i].Name, value: result[i].Id });
              }
              this.supervisor_option = supervisor_array;
        }).catch(error => {
            console.log('error', error)
        })
    }
    loggin_user
    get_loggedin_user_details(){
        get_loggedin_user()
        .then(result => {
            console.log('logged in details ',result);
            
            this.loggin_user = result[0].Id;
            console.log('supervisor_value ',this.supervisor_value);
            this.get_supervisor_details();
            
        }).catch(error => {
            console.log('error', error)
        }) 
    }
    Open_backingList =false
    backing_bid(event){
        this.Open_backingList =!this.Open_backingList;
    }
    closebackinglist() {
        this.Open_backingList =!this.Open_backingList;
    }
    searchBackingDataTable(event) {
        var searchString = event.target.value.toUpperCase();
        var allRecords = this.backingFilter;
        var searchResults = [];
        var i;
        console.log('searchString', searchString);
        for (i = 0; i < allRecords.length; i++) {
            console.log('i== ', i);
            console.log('forloop', allRecords[i].Bidder);
            if ((allRecords[i].Bidder) && (allRecords[i].Bidder.toUpperCase().includes(searchString)) ||
                (allRecords[i].Category) && (allRecords[i].Category.toUpperCase().includes(searchString)) ||
                (allRecords[i].Master_item) && (allRecords[i].Master_item.toUpperCase().includes(searchString))) {
                searchResults.push(allRecords[i]);
                console.log('111', allRecords[i].Master_item);
            }
        }
       this.Backing_records =searchResults
    }
}
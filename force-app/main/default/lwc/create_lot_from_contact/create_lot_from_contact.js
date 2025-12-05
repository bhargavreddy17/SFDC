import { LightningElement, api, track, wire } from 'lwc';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import lot_OBJECT from '@salesforce/schema/Lot__c';
import pickuploc from '@salesforce/apex/create_lot_from_contact_lwc_cntrl.getAccoutAddress';
import allpickuploc from '@salesforce/apex/create_lot_from_contact_lwc_cntrl.getalladdress';
import allcontact from '@salesforce/apex/create_lot_from_contact_lwc_cntrl.getallcontact';
import filteredcontact from '@salesforce/apex/create_lot_from_contact_lwc_cntrl.getfilteredcontact'; 
import get_filtered_accnt_address from '@salesforce/apex/create_lot_from_contact_lwc_cntrl.get_filtered_accnt_address';
import get_owner_value from '@salesforce/apex/create_lot_from_contact_lwc_cntrl.get_owner_value';
import get_loggedin_user from '@salesforce/apex/create_lot_from_contact_lwc_cntrl.get_loggedin_user';
import fetchRecordTypeValues from '@salesforce/apex/create_lot_from_contact_lwc_cntrl.fetchRecordTypeValues';
import get_accnt_address from '@salesforce/apex/create_lot_from_contact_lwc_cntrl.get_accnt_address';
import getcondetails from '@salesforce/apex/create_lot_from_contact_lwc_cntrl.getcondetails';
import { NavigationMixin } from 'lightning/navigation';
import { CloseActionScreenEvent } from "lightning/actions";
import { loadStyle } from "lightning/platformResourceLoader";
import modal from "@salesforce/resourceUrl/incmodalsize";
const columns = [
    { label: 'Name', fieldName: 'Name' },
    { label: 'City', fieldName: 'City__c' },
    { label: 'Country', fieldName: 'Country__c' },
    { label: 'Full Address', fieldName: 'Full_Address__c' }
];
const contactcolumns = [
    { label: 'Name', fieldName: 'Name' }
];


export default class Create_lot_from_contact extends LightningElement {

    

    activeSections = ['A', 'B', 'C', 'D', 'E', 'F', 'G'];
    @api lotrecordtype;
    @api recordTypeId
    @api recordId;
    @track conatact;
    @track account;
    @track isModalOpen = false;
    @api columns = columns;
    @api contactcolumns = contactcolumns;
    
    @track records = [];
    @api error;
    @track allrecords = [];
    @track contactdata = [];
    owner_array = [];
    combo_options = [];
    new_combo_options = [];
    owner_value
    value
    rctypevalue=[];
    brokered_lot
    in_house_lot
    brokered_id = '0122E000001A1pmQAC';
    in_house_id = '0122E000001A1pnQAC'
    recordtpyelot = true;
    selectedaddress = [];
    pickupaddress;
    preselectedpick = [];
    openlotdetail = false;
    @track selectedValue;
    isAccntAddresOpen = false;
    accnt_adress_data
    Acc_Address
    selectedAccnt_address=[]
    search_accnt_address_key
    error
    lotrectypeoptions
    
   connectedCallback() {
    loadStyle(this, modal);
    fetchRecordTypeValues({

    }).then(result => {
        var combo_box=[]
        console.log('1234',result);
        var i;
        for(i=0;i<result.length;i++){
            console.log('1234',result);
            combo_box.push({label: result[i].rectypename, value:result[i].rectypeid });
       }
        this.lotrectypeoptions =combo_box
    })
    .catch(error => {
        console.log('12345',error);
    })      
    } 
    handlerecordtype(event) {
        var rctype = event.target.value;
        console.log('rctype', rctype.name);
        this.rctypevalue = rctype;
    }
    handleOnLoad(event) {
        console.log('onload');
        let localloc = [];
        var record = event.detail.records;
        if (record) {
            var fields = record[this.recordId].fields;
            const accountname = fields.Account__c.value;
            const contactname = fields.Contact__c.value;
            const pickuploc = fields.Pickup_Address__c.value;
            this.account = accountname;
            this.contact = contactname;

            localloc.push(pickuploc);
            this.preselectedpick = localloc;
            console.log(accountname);
           
        }
    }
    lottypevalue;
    handlelotdetail(event) {
        this.openlotdetail = true;
        this.recordtpyelot = false;
        this.lotrecordtype = this.rctypevalue;
        if(this.lotrecordtype == this.brokered_id ){
            this.brokered_lot = true;
            this.rctypevalue = 'Brokered';
            this.in_house_lot = false;
         //   this.openlotdetail =true
        }else{
            this.in_house_lot = true;
            this.rctypevalue = 'In-house';
            this.brokered_lot = false;
         //   this.openlotdetail =true
        }
        
        console.log('-------', this.lotrecordtype.data);
        this.loggedin_user();
        this.get_owner();
        this.getcontactdetails();

    }
    getcontactdetails(){
        getcondetails({
            con_id:this.recordId
        })
        .then(result=>{
            this.account = result.AccountId;
            this.conatact = result.Id;
        })
        .error(error=>{

        })
       
    }
    pickuploc(event) {
        console.log('pickup', this.account);
        pickuploc({
                acc: this.account
            })
            .then(result => {
                console.log(' Asset Information => ', result);
                this.records = result;
                this.allrecords = result;
                this.isModalOpen = true;
                var el = this.template.querySelector('lightning-datatable');
                console.log('----', this.preselectedpick);
                console.log('======', this.pickupaddress);
                let selectedloc = [];
                selectedloc.push(this.pickupaddress);
                if (this.pickupaddress != undefined) {
                    this.preselectedpick = selectedloc;
                }
                //el.setselectedRows = this.preselectedpick;

            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
                this.error = error;
            })

    }


    closeModal() {
        // to close modal set isModalOpen tarck value as false
        this.isModalOpen = false;
        
        
    }
    closelotModal() {
        const lwcInputFields = this.template.querySelectorAll(
            'lightning-input-field'
        );
        if (lwcInputFields) {
            lwcInputFields.forEach(field => {
                field.reset();
            });
        }
        this.openlotdetail = false;
        let closelotaura = true;
        
        const valueChangeEvent = new CustomEvent("closelotmodalaura", {
            detail: { closelotaura }
        });
       
        this.dispatchEvent(valueChangeEvent);
        this.dispatchEvent(new CloseActionScreenEvent());
   //     eval("$A.get('e.force:refreshView').fire();");
      
    }
   
    closerecdModal() {
        this.recordtpyelot = false;
        this.closelotModal();
    }
    handleaccountchange(event) {
        var acc = event.target.value;
        this.account = acc;
    }
    submitDetails() {
        let selectaddress = [];
        var el = this.template.querySelector('lightning-datatable');
        var selected = el.getSelectedRows();
        console.log(JSON.stringify(selected));
        //  alert(JSON.stringify(selected));
        selectaddress = selected;
        this.selectedaddress = selectaddress;
        // alert(this.selectedaddress[0].Id);
        this.pickupaddress = this.selectedaddress[0].Id;
        this.isModalOpen = false;
    }
    searchlockey;
    locsearch(event) {
        this.searchlockey = event.target.value;
        console.log('this.searchlockey empty--', this.searchlockey);
        if (this.searchlockey === '') {
            pickuploc({
                    acc: this.account
                })
                .then(result => {
                    console.log(' Asset Information => ', result);
                    this.records = result;
                    this.allrecords = result;
                    this.isModalOpen = true;
                    var el = this.template.querySelector('lightning-datatable');
                    console.log('----', this.preselectedpick);
                    console.log('======', this.pickupaddress);
                    let selectedloc = [];
                    selectedloc.push(this.pickupaddress);
                    if (this.pickupaddress != undefined) {
                        this.preselectedpick = selectedloc;
                    }
                    //el.setselectedRows = this.preselectedpick;

                })
                .catch(error => {
                    console.log(' Error =>', error);
                    console.log('only error');
                    this.error = error;
                })
        }
    }
    locationchange(event) {
        let localpick = [];
        const pickup = event.target.value;
        console.log('changedloc', pickup);
        localpick.push(pickup);
        this.preselectedpick = localpick;

    }
    filterloc() {
        allpickuploc({
                searchKey: this.searchlockey,
                acc: this.account
            })
            .then(result => {
                console.log(' sosl Information => ', result[0]);
                this.records = result[0];


            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
                this.error = error;
            })
    }
    iscontactOpen = false;
    handlecontact(event) {

        allcontact({
                acc: this.account
            })
            .then(result => {
                this.contactdata = result;
                this.iscontactOpen = true;
            })
            .catch(error => {
                this.error = error;
            })
    }
    closecontactModal(event) {
        this.iscontactOpen = false;
        this.lotrecordtype ='';
    }
    close_Accnt_address_Modal(){
        this.isAccntAddresOpen = false;
    }
    selectedcontact;
    submitcontact() {
        let selectedcon = [];
        var el = this.template.querySelector('lightning-datatable');
        var selected = el.getSelectedRows();
        console.log(JSON.stringify(selected));
        //  alert(JSON.stringify(selected));
        selectedcon = selected;
        this.selectedcontact = selectedcon;
        // alert(this.selectedaddress[0].Id);
        this.conatact = this.selectedcontact[0].Id;
        this.iscontactOpen = false;
    }
    submit_Acnnt_address(){
        let selectedcon = [];
        var el = this.template.querySelector('lightning-datatable');
        var selected = el.getSelectedRows();
        console.log('at 290',JSON.stringify(selected));
        //  alert(JSON.stringify(selected));
        
    //    this.selectedAccnt_address = selected;
         console.log('accnt adress id ',selected);
        this.Acc_Address = selected[0].Id;
        this.isAccntAddresOpen = false;
    }

    accnt_address_search(event){
     this.search_accnt_address_key = event.target.value;
     console.log('key value',this.search_accnt_address_key);
     if (this.search_accnt_address_key === '') {
        get_accnt_address({
            ship_to_id: this.ship_to
        })
        .then(result => {
            this.accnt_adress_data = result;
          
        })
        .catch(error => {
            this.error = error;
        })
    }
    
}
    searchconkey;
    consearch(event) {
        this.searchconkey = event.target.value;
        console.log('this.searchlockey empty--', this.searchconkey);
        if (this.searchconkey === '') {
            allcontact({
                    acc: this.account
                })
                .then(result => {
                    this.contactdata = result;
                    this.iscontactOpen = true;
                })
                .catch(erroe => {
                    this.error = error;
                })
        }
    }
    filtercontact() {
        filteredcontact({
                searchKey: this.searchconkey,
                acc: this.account
            })
            .then(result => {
                console.log(' sosl Information => ', result[0]);
                this.contactdata = result[0];


            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
                this.error = error;
            })
    }

    filter_accnt_address(){
        console.log('this.search_accnt_address_key ',this.search_accnt_address_key);
        console.log('this.ship_to_id ',this.ship_to);
        get_filtered_accnt_address({
            searchKey: this.search_accnt_address_key,
            acc: this.ship_to
        })
        .then(result => {
            console.log(' sosl Information => ', result);
            this.accnt_adress_data = result[0];
            


        })
        .catch(error => {
            console.log(' Error =>', error);
            console.log('only error');
            this.error = error;
        })
    }
    redirect = true;
    handlesucess(event) {
        // alert('Lot Created Successfully');
        this.recordtpyelot = false;
        this.openlotdetail = false;
        const lwcInputFields = this.template.querySelectorAll(
            'lightning-input-field'
        );
        if (lwcInputFields) {
            lwcInputFields.forEach(field => {
                field.reset();
            });
        }
        console.log('handleSuccess' + event.detail.id)
        let creditnoteId = event.detail.id;
        const valueChangeEvent = new CustomEvent("savesuccess", {
            detail: { creditnoteId }
        });
        // Fire the custom event
        this.dispatchEvent(valueChangeEvent);
    
        this.closelotModal();
    }
    handleerror(event) {
        console.log(event.detail);
    }

    get_owner(){

        get_owner_value()
        .then(result => {
            console.log(' owner list => ', result);
            var i;
           
            for(i=0;i<result.length;i++){
                this.combo_options.push({label: result[i].Name, value:result[i].Id });
           }
            console.log('combo option 2',this.combo_options);
            this.new_combo_options = this.combo_options;
        })
        .catch(error => {
            console.log(' Error =>', error);
           
        })
    }

    handleChange(event){
        this.owner_value = event.target.value;
        console.log(' owner value =>', this.owner_value);
     }

    loggedin_user(){
        get_loggedin_user()
        .then(result => {
            var i;
            var loggin_user;
            console.log(' loggedin user  => ', result);
            console.log(' owner array initial  => ', this.owner_array);
            loggin_user = result[0].Id
            this.combo_options.push({label: result[0].Name, value:result[0].Id });
            console.log( 'user log in array',this.combo_options)
    /*
            for(i=0;i<this.owner_array.length;i++){
            this.combo_options.push({label: this.owner_array[i].Name, value:this.owner_array[i].Id });
            }

            console.log('combo option 3',this.combo_options);
    */        

          
            this.owner_value = loggin_user;

            
        })
        .catch(error => {
            console.log(' logged in Error =>', error);
           
        })
    }
    handleaccntadress(){
        get_accnt_address({
            ship_to_id: this.ship_to
        })
        .then(result => {
            this.accnt_adress_data = result;
            this.isAccntAddresOpen = true;
        })
        .catch(error => {
            this.error = error;
        })
    }
    handle_ship_to_change(event){
        var ship_to_accnt = event.target.value;
        this.ship_to = ship_to_accnt
        console.log('ship to ',event.target.value);

        
    }
}
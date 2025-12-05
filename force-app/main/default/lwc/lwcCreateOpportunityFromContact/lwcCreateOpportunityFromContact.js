import { LightningElement, track, api } from 'lwc';
import pickuploc from '@salesforce/apex/createLotLwc.getAccoutAddress';
import con_detail from '@salesforce/apex/lwccreateoppfromcontactCntrl.loadcontactdetail';
import get_owner_value from '@salesforce/apex/lwccreateoppfromcontactCntrl.get_owner_value';
import get_loggedin_user from '@salesforce/apex/lwccreateoppfromcontactCntrl.get_loggedin_user';
import allaccadd from '@salesforce/apex/lwccreateoppfromcontactCntrl.getAccoutAddress';
import { CloseActionScreenEvent } from 'lightning/actions';
import { getRecordNotifyChange } from 'lightning/uiRecordApi'
import get_pickup_location_state from '@salesforce/apex/createLotLwc.get_pickup_location_state';
import { NavigationMixin } from 'lightning/navigation';
const columns = [
    { label: 'Name', fieldName: 'Name' },
    { label: 'City', fieldName: 'City__c' },
    { label: 'Country', fieldName: 'Country__c' },
    { label: 'Full Address', fieldName: 'Full_Address__c' }
];
export default class LwcCreateOpportunityFromContact extends NavigationMixin(LightningElement) {
    @api recordId;
    @track account;
    @track cont;
    @track closedt;
    @track stagename;
    @track no_tapes;
    @track no_drives;
    @track description;
    @track defaul_ser;
    @track qtyasst;
    @track repoting;
    @track pickuplocation;
    @track ddrequirement;
    @track customer_exp
    @track isModalOpen = false;
    @track Addaddresstemp = false;
    @api columns = columns;
    selectedaddress = [];
    pickupaddress
    error
    @track preselectedpick
    account_adress_id
    location_state
    owner_array = [];
    combo_options= [];
    owner_value
    value
    new_combo_options=[];
    oppid;

    handleaccountchange(event) {
        var acc = event.target.value;
        this.account = acc;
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

    handle_accnt_address_change(event){
      console.log('acc-add ',event.detail.value);
      this.account_adress_id = event.target.value
      console.log('accnt-addres-id',this.account_adress_id);
      get_pickup_location_state({
        accnt_address: this.account_adress_id
    })
    .then(result => {
        console.log(' state  => ', result);
        console.log('length ',result.length);
        if(result.length!= 0){
            this.location_state = result[0].Id;
        }else{
            this.location_state = '';
        }
    })
    .catch(error => {
        console.log(' error  => ', error);
    })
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
    closeModal() {
        // to close modal set isModalOpen tarck value as false
        this.isModalOpen = false;
    }
    closeModaladdress() {
        this.Addaddresstemp = false;
    }
    closeModalmain(event) {

        this.dispatchEvent(new CloseActionScreenEvent());
    }
    closelotModal() {
        this.dispatchEvent(new CloseActionScreenEvent());
        let closelotaura = true;
        const valueChangeEvent = new CustomEvent("closelotmodalaura", {
            detail: { closelotaura }
        });
        // Fire the custom event
        this.dispatchEvent(valueChangeEvent);
    }
    handleload(event) {
        // alert(this.recordId)
        con_detail({
                recid: this.recordId
            })
            .then(result => {
                var days = 7;
                var date = new Date();
                var res = date.setTime(date.getTime() + (days * 24 * 60 * 60 * 1000));
                date = new Date(res);
                console.log(date.toISOString().slice(0, 10))
                console.log(' success ', result);
                console.log(' success ', result[0].AccountId);
                console.log(' success ', result[0].Id);
                this.account = result[0].AccountId
                this.cont = result[0].Id
                this.closedt = date.toISOString().slice(0, 10)
                this.stagename = 'Just Added'

               
                this.get_owner();
            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
                this.error = error;
            })

    }
    handlesucess(event) {
        console.log(' success ', event.detail.id);
        this.oppid = event.detail.id;
        getRecordNotifyChange([{ recordId: event.detail.id }]);
     //   this.navigateToNewOpportunityPage();
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    handleerror() {
        console.log(' error ');
    }
    handlecontact(event) {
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
    AddAddress() {
        this.Addaddresstemp = true;
    }
    handleaccountadresssubmit(event) {
        console.log(' Account Address ', event.detail.id);
        this.pickupaddress = event.detail.id;
        this.Addaddresstemp = false;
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
            this.loggedin_user();  
             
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
         
            loggin_user = result[0].Id
            this.combo_options.push({label: result[0].Name, value:result[0].Id });
            console.log( 'user log in array   hello 123 ',this.combo_options)
            this.new_combo_options = this.combo_options;  
            console.log('new_combo_options ',this.new_combo_options);   
        
            this.owner_value = loggin_user;

            
        })
        .catch(error => {
            console.log(' logged in Error =>', error);
           
        })
    }

    navigateToNewOpportunityPage() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                objectApiName: 'Opportunity',
                recordId: this.oppid ,
                actionName: 'view'
            },
        });
    }

}
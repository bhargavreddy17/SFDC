import { LightningElement, api, track, wire } from 'lwc';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import lot_OBJECT from '@salesforce/schema/Lot__c';
import pickuploc from '@salesforce/apex/createLotLwc.getAccoutAddress';
import allpickuploc from '@salesforce/apex/createLotLwc.getalladdress';
import allcontact from '@salesforce/apex/createLotLwc.getallcontact';
import filteredcontact from '@salesforce/apex/createLotLwc.getfilteredcontact';
import { NavigationMixin } from 'lightning/navigation';
const columns = [
    { label: 'Name', fieldName: 'Name' },
    { label: 'City', fieldName: 'City__c' },
    { label: 'Country', fieldName: 'Country__c' },
    { label: 'Full Address', fieldName: 'Full_Address__c' }
];
const contactcolumns = [
    { label: 'Name', fieldName: 'Name' }
];
export default class CreateLotLwc extends LightningElement {
    activeSections = ['A', 'B', 'C', 'D'];
    @api lotrecordtype;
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
    rctypevalue;

    selectedaddress = [];
    pickupaddress;
    preselectedpick = [];
    openlotdetail = true;
    @track selectedValue;
    @track options = [];
    @wire(getObjectInfo, { objectApiName: lot_OBJECT })
    accObjectInfo({ data, error }) {
        if (data) {
            let optionsValues = [];
            const rtInfos = data.recordTypeInfos;
            let rtValues = Object.values(rtInfos);
            for (let i = 0; i < rtValues.length; i++) {
                if (rtValues[i].name !== 'Master') {
                    optionsValues.push({
                        label: rtValues[i].name,
                        value: rtValues[i].recordTypeId
                    })
                }
            }

            this.options = optionsValues;
        } else if (error) {
            window.console.log('Error ===> ' + JSON.stringify(error));
        }
    }
    connectedCallback() {
        // alert('lotrecordtype', this.lotrecordtype);
        console.log('-----', this.recordId);
        if (this.recordId) {
            this.openlotdetail = true;
        }
    }
    handlerecordtype(event) {
        var rctype = event.target.value;
        console.log('rctype', rctype.name);
        this.rctypevalue = rctype;
    }
    handleOnLoad(event) {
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
        this.lottypevalue = this.rctypevalue;
        console.log('-------', this.lotrecordtype.data);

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
        this.openlotdetail = false;
        let closelotaura = true;
        const valueChangeEvent = new CustomEvent("closelotmodalaura", {
            detail: { closelotaura }
        });
        // Fire the custom event
        this.dispatchEvent(valueChangeEvent);
    }
    recordtpyelot = true;
    closerecdModal() {
        this.recordtpyelot = false;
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
            .catch(erroe => {
                this.error = error;
            })
    }
    closecontactModal(event) {
        this.iscontactOpen = false;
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
    redirect = true;
    handlesucess(event) {
        // alert('Lot Created Successfully');
        this.recordtpyelot = false;
        this.openlotdetail = false;

        console.log('handleSuccess' + event.detail.id)
        let creditnoteId = event.detail.id;
        const valueChangeEvent = new CustomEvent("savesuccess", {
            detail: { creditnoteId }
        });
        // Fire the custom event
        this.dispatchEvent(valueChangeEvent);
    }
    handleerror(event) {
        console.log(event.detail);
    }
}
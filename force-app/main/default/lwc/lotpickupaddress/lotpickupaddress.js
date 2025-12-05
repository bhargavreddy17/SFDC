import { LightningElement, api, track } from 'lwc';
import { CloseActionScreenEvent } from "lightning/actions";
import { getRecordNotifyChange } from 'lightning/uiRecordApi';
import allpickuploc from '@salesforce/apex/LotPickUpAddress.getalladdress';
import pickuploc from '@salesforce/apex/LotPickUpAddress.getAccoutAddress';
import getlotdet from '@salesforce/apex/LotPickUpAddress.getdetails';
import updatelot from '@salesforce/apex/LotPickUpAddress.updaterec';
const columns = [
    { label: 'Name', fieldName: 'Name' },
    { label: 'City', fieldName: 'City__c' },
    { label: 'Country', fieldName: 'Country__c' },
    { label: 'Full Address', fieldName: 'Full_Address__c' }
];
export default class Lotpickupaddress extends LightningElement {
    @api recordId
    @api columns = columns;
    @track records = [];
    @api lot = []
    @api error;
    @api account
    @track allrecords = [];
    selectedaddress = [];
    pickupaddress;
    preselectedpick = [];
    searchlockey;
    getlotdetails(event) {

        getlotdet({
            lotId: this.recordId
        }).then(result => {
            this.lot = result
            console.log(this.lot)
            this.account = result[0].Account__c
            this.pickupaddress = result[0].Pickup_Address__c
            this.pickuploc();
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
                var el = this.template.querySelector('lightning-datatable');
                console.log('----', this.preselectedpick);
                console.log('======', this.pickupaddress);
                let selectedloc = [];
                selectedloc.push(this.pickupaddress);
                if (this.pickupaddress != undefined) {
                    this.preselectedpick = selectedloc;
                }

            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
                this.error = error;
            })

    }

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
                    var el = this.template.querySelector('lightning-datatable');
                    console.log('----', this.preselectedpick);
                    console.log('======', this.pickupaddress);
                    let selectedloc = [];
                    selectedloc.push(this.pickupaddress);
                    if (this.pickupaddress != undefined) {
                        this.preselectedpick = selectedloc;
                    }
                })
                .catch(error => {
                    console.log(' Error =>', error);
                    console.log('only error');
                    this.error = error;
                })
        }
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
    submitDetails() {
        let selectaddress = [];
        var el = this.template.querySelector('lightning-datatable');
        var selected = el.getSelectedRows();
        console.log(JSON.stringify(selected));
        selectaddress = selected;
        this.selectedaddress = selectaddress;
        this.pickupaddress = this.selectedaddress[0].Id;
        updatelot({
                recid: this.recordId,
                locid: this.pickupaddress
            })
            .then(result => {
                console.log(' success ', result);
                getRecordNotifyChange([{ recordId: this.recordId }]);
                this.dispatchEvent(new CloseActionScreenEvent());
            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
                this.error = error;
            })
    }
    closeModal() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
}
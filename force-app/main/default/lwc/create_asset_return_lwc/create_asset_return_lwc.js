import { LightningElement ,api } from 'lwc';
import create_asset_return from '@salesforce/apex/create_asset_return_lwc_cntrl.create_asset_return';
import searchassets from '@salesforce/apex/create_asset_return_lwc_cntrl.Asset_To_Lwc';
import Update_assetes from '@salesforce/apex/create_asset_return_lwc_cntrl.Update_assetes';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from "lightning/actions";
const columns = [
    { label: 'assetId', fieldName: 'Id' },
    { label: 'SKU', fieldName: 'SKU__c' },
    { label: 'Sales Order', fieldName: 'Sales_Order_Number__c' },
    { label: 'Serial Number', fieldName: 'Serial_Number__c' },
    { label: 'Sold Price', fieldName: 'Sold_Price__c' }
];
let mycolumns = columns.filter(col => col.label !== 'assetId');
export default class Create_asset_return_lwc extends LightningElement {

    activeSections = ['B'];
    

    get options() {
        return [
            { label: 'Single Asset', value: 'Asset' },
            { label: 'All Asset of Sales Order', value: 'Salesorder' },
        ];
    }

    account_value;
    received_date_value;
    comment_value;
    Assetsearch;
    salesorder;
    @api columns = mycolumns
    value = 'Asset';
    records = []
    @api recordId
    myarray
    IDtoapex

    assetid = [];
    searchidtype
    Assetsearch = true
    salesorder = false
    asset_return_Id
    showsuccess() {
        // alert("Successfully Updated New Location");
        const evt = new ShowToastEvent({
            title: "Success",
            message: "Assets added to Asset Return",
            variant: "success",
            mode: "dismissible",
        });
        this.dispatchEvent(evt);
    }
    showserror() {
        // alert("Successfully Updated New Location");
        const evt = new ShowToastEvent({
            title: "Error",
            message: "Asset already added to Asset Return",
            variant: "error",
            mode: "dismissible",
        });
        this.dispatchEvent(evt);
    }
    showserrorfornotsold() {
        // alert("Successfully Updated New Location");
        const evt = new ShowToastEvent({
            title: "Error",
            message: "Unsold assets cann't be returned",
            variant: "error",
            mode: "dismissible",
        });
        this.dispatchEvent(evt);
    }
    showserrorfornotinsold(){
        const evt = new ShowToastEvent({
            title: "Error",
            message: "Asset not in Sold Stage",
            variant: "error",
            mode: "dismissible",
        });
        this.dispatchEvent(evt);
    }

    
    get options() {
        return [
            { label: 'Single Asset', value: 'Asset' },
            { label: 'All Asset of Sales Order', value: 'Salesorder' },
        ];
    }
    handleButtongroup(event) {
        this.value = event.target.value
        if (event.target.value == 'Asset') {
            console.log('event.target.value', event.target.value)

            this.Assetsearch = true
            this.salesorder = false

            console.log('event.target.value', event.target.value)
        } else {
            this.Assetsearch = false
            this.salesorder = true
        }
        console.log('this.value', this.value);
    }
    datalist = []
    handleasset(event) {
        console.log('value--', this.value)
        console.log('--------', JSON.stringify(event.detail));
        var rcdid = event.detail.recordId;
        console.log('sales order', rcdid);
        this.IDtoapex = rcdid
        searchassets({
                searchId: rcdid,
                Idtype: this.value
            }).then(result => {
                console.log(' Asset Information => ', result);
                console.log(' Asset stage => ', result[0].Asset_Stage__c);
                if (result.length == 0) {
                    this.showserror();
                }else if (result[0].Sales_Order_Number__c == null) {
                    this.showserrorfornotsold();
                }
                else if (result[0].Asset_Stage__c != 'Sold') {
                    this.showserrorfornotinsold();
                } 
                else if (this.assetid.indexOf(result[0].Id) == -1) {
                    this.assetid.push(result[0].Id);
                    this.datalist = [...this.datalist, result[0]];
                    console.log('myarray', this.datalist);
                    //  this.dataList = this.myarray;
                }


            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
            })
    }
    searchasset(event) {
        var rcdid = event.detail.recordId;
        this.IDtoapex = rcdid
        console.log('--------', JSON.stringify(event.detail));
        console.log('SO', rcdid);
        searchassets({
                searchId: rcdid,
                Idtype: this.value
            }).then(result => {
                console.log(' Asset Information => ', result);
                this.datalist = result;
            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
            })

    }
    datatableselection(event) {
        const manuallselect = event.detail.selectedRows
        var rowsselect = [];
        var i
        for (i = 0; i < manuallselect.length; i++) {
            rowsselect.push(manuallselect[i].Id)
            console.log(rowsselect)
        }
        this.myarray = rowsselect
        console.log(rowsselect);
        console.log(JSON.stringify(manuallselect));
        console.log(this.myarray);

    }
    updateasset() {
        console.log('Button Clicked');
        var rcdid = this.IDtoapex
        var asset_return;
        Update_assetes({
                Asset_Return: this.asset_return_Id,
                asset_Ids: this.myarray,
                searchId: rcdid,
                Idtype: this.value
            }).then(result => {
                this.myarray = []
                    //  this.datalist = []
                console.log(' Asset Information => ', result);
                console.log(' Asset R id => ', this.asset_return_Id);
                asset_return = this.asset_return_Id;
                this.showsuccess();
                const lwcInputFields = this.template.querySelectorAll(
                    'lightning-input-field'
                );
                if (lwcInputFields) {
                    lwcInputFields.forEach(field => {
                        field.reset();
                    });
                }
                const valueChangeEvent = new CustomEvent("savesuccess", {
                    detail: { asset_return }
                });
                // Fire the custom event
                this.dispatchEvent(valueChangeEvent);
                this.dispatchEvent(new CloseActionScreenEvent());
                this.datalist = result;
            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
            })
    }
    handleOnLoad(){
     console.log('inside handle load');
    }
   
    
    handleerror(){

    }

    handleButtongroup(){

    }

    handle_account_change(event){
       this.account_value = event.target.value;
       console.log('account',this.account_value);
    }

    handle_recevedate_change(event){
        this.received_date_value = event.target.value;
        console.log('account',this.received_date_value);
    }

    handle_comment_change(event){
        this.comment_value = event.target.value;
        console.log('account',this.comment_value);
    }
    

    create_asset_return(){
        console.log('insert method');
        create_asset_return({
            account_id: this.account_value,
            received_date: this.received_date_value,
            comment:this.comment_value
        }).then(result => {
            console.log('result',result);
            this.asset_return_Id = result.Id;
            this.updateasset();
        })
        .catch(error => {
            console.log(' Error =>', error);
            console.log('only error');
        })
    }

    handleButtongroup(event) {
        this.value = event.target.value
        if (event.target.value == 'Asset') {
            console.log('event.target.value', event.target.value)

            this.Assetsearch = true
            this.salesorder = false

            console.log('event.target.value', event.target.value)
        } else {
            this.Assetsearch = false
            this.salesorder = true
        }
        console.log('this.value', this.value);
    }
    handle_cancel(){
        let close_asset_return_aura = true;
        const valuechange = new CustomEvent("closeform", {
            detail: { close_asset_return_aura }
        });
        // Fire the custom event
        this.dispatchEvent(valuechange);
    }

}
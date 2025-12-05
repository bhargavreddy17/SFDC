import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import searchassets from '@salesforce/apex/Asset_Return_Lwc_cntrl.Asset_To_Lwc';
import Update_assetes from '@salesforce/apex/Asset_Return_Lwc_cntrl.Update_assetes';
const columns = [
    { label: 'assetId', fieldName: 'Id' },
    { label: 'SKU', fieldName: 'SKU__c' },
    { label: 'Sales Order', fieldName: 'Sales_Order_Number__c' },
    { label: 'Serial Number', fieldName: 'Serial_Number__c' },
    { label: 'Sold Price', fieldName: 'Sold_Price__c' }
];
let mycolumns = columns.filter(col => col.label !== 'assetId');
export default class Asset_Return extends LightningElement {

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

        this.IDtoapex = rcdid
        searchassets({
                searchId: rcdid,
                Idtype: this.value
            }).then(result => {
                console.log(' Asset Information => ', result);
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
        Update_assetes({
                Asset_Return: this.recordId,
                asset_Ids: this.myarray,
                searchId: rcdid,
                Idtype: this.value
            }).then(result => {
                this.myarray = []
                    //  this.datalist = []
                console.log(' Asset Information => ', result);
                this.showsuccess();
                this.datalist = result;
            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
            })
    }
}
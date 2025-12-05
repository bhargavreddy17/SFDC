import { LightningElement, api, wire } from 'lwc';
import update_asset_so from '@salesforce/apex/Salesorder_asset_import_controller.update_asset_with_so_and_sold_price_on_id';
import update_asset_so_name from '@salesforce/apex/Salesorder_asset_import_controller.update_asset_with_so_and_sold_price_on_Name';
import update_asset_so_sop from '@salesforce/apex/Salesorder_asset_import_controller.update_assets_with_so_sop_soldprice_on_id';
import update_asset_so_sop_on_name from '@salesforce/apex/Salesorder_asset_import_controller.update_assets_with_so_sop_soldprice_on_name';
import remove_asset_so_sop_soldprice from '@salesforce/apex/Salesorder_asset_import_controller.remove_so_sop_soldprice';
import get_asset from '@salesforce/apex/Salesorder_asset_import_controller.get_asset';
import get_asset_blank from '@salesforce/apex/Salesorder_asset_import_controller.get_asset_blank';
import update_so_pkg from '@salesforce/apex/Salesorder_asset_import_controller.update_so_pkg_on_id';
import update_so_pkg_on_name from '@salesforce/apex/Salesorder_asset_import_controller.update_so_pkg_on_name';
import { CloseActionScreenEvent } from 'lightning/actions'; 
import { exportCSVFile } from 'c/utils'
import { ShowToastEvent } from 'lightning/platformShowToastEvent';  
export default class Salesorder_asset_import extends LightningElement {

    asset_header = {
        Id: "Id",
        Sales_Order_Number__c: "SalesOrder Number",
        SOPackage__c: "SOPackage",
        Sold_Price__c: "Sold Price"

    }
    asset_header_for_blank = {
        asset_id: "Asset Id/Name",
        salesorder_name: "SalesOrder Id/SalesOrder Number",
        so_pkg_name: "SOPackage Id/SOPackage Number",
        sold_price: "Sold Price"

    }
    asset_header_failed = {
        asset_id: "Asset Id",
        asset_name: "Asset Name",
        asset_stage: "Asset Stage",
        asset_error: "Status"

    }
    get options() {
        return [
            { label: 'ID', value: 'ID' },
            { label: 'Name', value: 'Name' },
        ];
    }
    documentId = '';
    @api recordId;
    isremove = false;
    radio_value;
    value = 'Name'
    exportContactData(event) {
        get_asset({
                salesorderId: this.recordId
            })
            .then(result => {
                console.log('I am in true', result)
                exportCSVFile( result, "Asset Salesorder")
               //this.downloadCSVFile(result,"Asset Salesorder");
            })
            .catch(error => {
                console.log('I am in false',JSON.stringify(error));
            })
    }

    exportBlankData(event){
        console.log('Inside export blank data');
        console.log('Id---', this.recordId);
        
        get_asset_blank({
                salesorderId: this.recordId
            })
            .then(result => {
                console.log('I am in blank data', result)
               // exportCSVFile(this.asset_header_for_blank, result, "Asset Salesorder Update_Blank")
                this.downloadCSVFile(result,"Asset Salesorder Update_Blank");
            })
            .catch(error => {
                console.log('I am in false');
            })
    }

    get acceptedCSVFormats() {
        return ['.csv'];
    }

    uploadcsvData(event) {
        this.documentId = event.detail.files[0].documentId;
        console.log('document value ' + this.documentId);
        console.log('record Value' + this.recordId)
    }

    handle_so_sold_price() {
        if (this.documentId == '') {
            const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please Upload the file',
                variant: 'Error',
            });
            this.dispatchEvent(evt);
        } else {
            console.log('radio value',this.radio_value);
            if(this.radio_value == 'ID'){
              
                update_asset_so({
                    documentId: this.documentId
                })
                .then(result => {
                    var asset_error_msg = '';
                    console.log('I am in true', result);
                    console.log('Size', result.length);
                    console.log('Size', JSON.stringify(result[0].asset_error));
                    asset_error_msg = result[0].asset_error;
                    if(result.length == 1 &&  result[0].asset_error == 'CSV format is not correct'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'The columns in your CSV file need to be rearranged as follows: Asset Name or Id | Sales Order Name or Id | Sold Price.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    
                    if(result.length == 1 &&  result[0].asset_error == 'You have selected different radio button'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Please select Name in "Import By" option, as CSV contains Name for import',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result.length == 1 &&  result[0].asset_error == 'ID/Name Mismatch'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'There is not a consistent naming convention for the CSV columns. All columns need just share a common format Id or Name to kick off the import procedure.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result[0].asset_error == 'Empty Values'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'There exist empty values in the CSV file.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                   // exportCSVFile(this.asset_header_failed, result, "Asset Process Log")
                   
                    this.downloadCSVFile(result,"Asset Process Log");
                    this.handleClose();
                })
                .catch(error => {
                    console.log('I am in false');
                    console.log('I am in error', error);
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: JSON.stringify(error.body.message),
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
                })
            }else{
              
                update_asset_so_name({
                    documentId: this.documentId
                })
                .then(result => {
                    var asset_error_msg = '';
                    console.log('I am in true', result);
                    console.log('Size', result.length);
                    console.log('Size', result[0].asset_error);
                   // exportCSVFile(this.asset_header_failed, result, "Asset Process Log")
                   if(result[0].asset_error == 'CSV format is not correct'){
                    console.log('format not right');
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: 'The columns in your CSV file need to be rearranged as follows: Asset Name or Id | Sales Order Name or Id | Sold Price.',
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
                    return;
                }
                if(result.length == 1 &&  result[0].asset_error == 'You have selected different radio button'){
                    console.log('format not right');
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: 'Please select ID in "Import By" option, as CSV contains ID for import',
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
                    return;
                }
                if(result.length == 1 &&  result[0].asset_error == 'ID/Name Mismatch'){
                    console.log('format not right');
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: 'There is not a consistent naming convention for the CSV columns. All columns need just share a common format Id or Name to kick off the import procedure.',
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
                    return;
                }

                if(result[0].asset_error == 'Empty Values'){
                    console.log('format not right');
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: 'There exist empty values in the CSV file.',
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
                    return;
                }
                    this.downloadCSVFile(result,"Asset Process Log");
                    this.handleClose();
                })
                .catch(error => {
                    
                    console.log('I am in error', error);
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: JSON.stringify(error.body.message),
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
                })
            }
            
        }
    }
    handle_so_sop_sold_price() {
        if (this.documentId == '') {
            const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please Upload the file',
                variant: 'Error',
            });
            this.dispatchEvent(evt);
        } else {
            if(this.radio_value == 'ID'){
                update_asset_so_sop({
                    documentId: this.documentId
                })
                .then(result => {
                    console.log('I am in true');
                    console.log('Size', result.length);
                    console.log('message', result[0].asset_error);
                    //exportCSVFile(this.asset_header_failed, result, "Asset Process Log")
                    if(result.length == 1 && result[0].asset_error == 'CSV format is not correct'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Please correct CSV format, columns sequence should be:- Asset Name or Id | Sales Order Name or Id | Sales Package Name or ID | Sold Price.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result.length == 1 &&  result[0].asset_error == 'You have selected different radio button'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Please select Name in "Import By" option, as CSV contains Name for import',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result.length == 1 &&  result[0].asset_error == 'Wrong Package ID'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Values under third coulmn is not correct SO-Package ID, It should contain only SO-Package ID ',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result.length == 1 &&  result[0].asset_error == 'ID/Name Mismatch'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'There is not a consistent naming convention for the CSV columns. All columns need just share a common format Id or Name to kick off the import procedure.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result[0].asset_error == 'Empty Values'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'There exist empty values in the CSV file.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    this.downloadCSVFile(result,"Asset Process Log");
                    this.handleClose();
                })
                .catch(error => {
                    console.log('I am in false');
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: JSON.stringify(error.body.message),
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
        
                })
            }else{
                update_asset_so_sop_on_name({
                    documentId: this.documentId
                })
                .then(result => {
                    console.log('I am in true');
                    console.log('Size', result.length);
                    console.log('Size', result[0].asset_error);
                    //exportCSVFile(this.asset_header_failed, result, "Asset Process Log")
                    if(result.length == 1 && result[0].asset_error == 'CSV format is not correct'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Please correct CSV format, columns sequence should be:- Asset Name or Id | Sales Order Name or Id | Sales Package Name or ID | Sold Price.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result.length == 1 &&  result[0].asset_error == 'You have selected different radio button'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Please select ID in "Import By" option, as CSV contains ID for import',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result.length == 1 &&  result[0].asset_error == 'Wrong Package ID'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Values under third coulmn is not correct SO-Package ID, It should contain only SO-Package Name ',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result.length == 1 &&  result[0].asset_error == 'ID/Name Mismatch'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'There is not a consistent naming convention for the CSV columns. All columns need just share a common format Id or Name to kick off the import procedure.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }

                    if(result[0].asset_error == 'Empty Values'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'There exist empty values in the CSV file.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    this.downloadCSVFile(result,"Asset Process Log");
                    this.handleClose();
                })
                .catch(error => {
                    console.log('I am in false');
                   if(JSON.stringify(error.body.message).includes('Sold Price cannot be negative') ){
                    console.log('sold price neagatv');
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: 'There may be a negative value in Sold Price ',
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
                    return;
                   }
                    
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: JSON.stringify(error.body.message),
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
                }) 
            }
            
        }
    }
    handle_update_package(){
        if (this.documentId == '') {
            const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please Upload the file',
                variant: 'Error',
            });
            this.dispatchEvent(evt);
        } else {
            if(this.radio_value == 'ID'){
                update_so_pkg({
                    documentId: this.documentId,
                    salesorder_id:this.recordId
                })
                .then(result => {
                    console.log('I am in true and updating package only');
                    console.log('result',result);
                    //exportCSVFile(this.asset_header_failed, result, "Asset Process Log")
                    if(result.length == 1 &&  result[0].asset_error == 'You have selected different radio button'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Please select Name in "Import By" option, as CSV contains Name for import',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result.length == 1 &&  result[0].asset_error == 'Wrong Package ID'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Values under third coulmn is not correct SO-Package ID, It should contain only SO-Package ID ',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result.length == 1 &&  result[0].asset_error == 'ID/Name Mismatch'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'There is not a consistent naming convention for the CSV columns. All columns need just share a common format Id or Name to kick off the import procedure.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result[0].asset_error =='CSV format is not correct'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Please correct CSV format, columns sequence should be:- Asset Name or Id | Sales Order Name or Id | Sales Package Name or ID | Sold Price.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result[0].asset_error == 'Empty Values'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'There exist empty values in the SO-Package Coulmn in CSV .',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    this.downloadCSVFile(result,"Asset Process Log");
                    this.handleClose();
                })
                .catch(error => {
                    console.log('I am in false');
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: JSON.stringify(error.body.message),
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
                })
            }else{
                update_so_pkg_on_name({
                    documentId: this.documentId,
                    salesorder_id:this.recordId
                })
                .then(result => {
                    console.log('I am in true and updating package only',result);
                    if(result.length == 1 &&  result[0].asset_error == 'You have selected different radio button'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Please select ID in "Import By" option, as CSV contains ID for import',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result.length == 1 &&  result[0].asset_error == 'Wrong Package Name'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Values under third coulmn is not correct SO-Package Name',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result.length == 1 &&  result[0].asset_error == 'ID/Name Mismatch'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'There is not a consistent naming convention for the CSV columns. All columns need just share a common format Id or Name to kick off the import procedure.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result[0].asset_error == 'Empty Values'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'There exist empty values in the CSV file.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    if(result[0].asset_error == 'CSV format is not correct'){
                        console.log('format not right');
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'Please correct CSV format, columns sequence should be:- Asset Name or Id | Sales Order Name or Id | Sales Package Name or ID | Sold Price.',
                                variant: 'error',
                                mode: 'sticky'
                            }),
                        );
                        return;
                    }
                    //exportCSVFile(this.asset_header_failed, result, "Asset Process Log")
                    this.downloadCSVFile(result,"Asset Process Log");
                    this.handleClose();
                })
                .catch(error => {
                    console.log('I am in false',error);
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: JSON.stringify(error.body.message),
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
                })
            }
            
        }
    }
    handle_remove_so_sop_sold_price() {
        if (this.documentId == '') {
            const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please Upload the file',
                variant: 'Error',
            });
            this.dispatchEvent(evt);
        } else {
         
            remove_asset_so_sop_soldprice({
                    documentId: this.documentId,
                    salesorderId: this.recordId
                })
                .then(result => {
                    console.log('I am in true');
                    console.log('I am in result',result);
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Sucess',
                            message: 'Successfully removed the Sales Order, SO-Package and Sold Price, For individual status check the downloaded CSV',
                            variant: 'success',
                            mode: 'sticky'
                        }),
                    );
                   // exportCSVFile(this.asset_header, result, "Asset Salesorder")

                    this.downloadCSVFile(result,"Asset Process Log");
                    this.handleClose();
                })
                .catch(error => {
                    console.log('I am in false');
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: JSON.stringify(error.body.message),
                            variant: 'error',
                            mode: 'sticky'
                        }),
                    );
                })
        }
    }

    handleClose() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    handle_remove_popUp() {
        if (this.documentId == '') {
            const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please Upload the file',
                variant: 'Error',
            });
            this.dispatchEvent(evt);
        } else {
            this.isremove = true;
        }
    }
    closeModal() {
        this.isremove = false;
    }
    handle_radio_change(event){
        console.log('radio value',event.target.value);
        this.radio_value = event.target.value
    }
 
    downloadCSVFile(data,filename) {   
        let rowEnd = '\n';
        let csvString = '';
        // this set elminates the duplicates if have any duplicate keys
        let rowData = new Set();
 
        // getting keys from data
        data.forEach(function (record) {
            Object.keys(record).forEach(function (key) {
                rowData.add(key);
            });
        });
 
        // Array.from() method returns an Array object from any object with a length property or an iterable object.
        rowData = Array.from(rowData);
         
        // splitting using ','
        csvString += rowData.join(',');
        csvString += rowEnd;
 
        // main for loop to get the data based on key value
        for(let i=0; i < data.length; i++){
            let colValue = 0;
 
            // validating keys in data
            for(let key in rowData) {
                if(rowData.hasOwnProperty(key)) {
                    // Key value 
                    // Ex: Id, Name
                    let rowKey = rowData[key];
                    // add , after every value except the first.
                    if(colValue > 0){
                        csvString += ',';
                    }
                    // If the column is undefined, it as blank in the CSV file.
                    let value = data[i][rowKey] === undefined ? '' : data[i][rowKey];
                    csvString += '"'+ value +'"';
                    colValue++;
                }
            }
            csvString += rowEnd;
        }
 
        // Creating anchor element to download
        let downloadElement = document.createElement('a');
 
        // This  encodeURI encodes special characters, except: , / ? : @ & = + $ # (Use encodeURIComponent() to encode these characters).
        downloadElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csvString);
        downloadElement.target = '_self';
        // CSV File Name
        downloadElement.download = filename+'.csv';
        // below statement is required if you are using firefox browser
        document.body.appendChild(downloadElement);
        // click() Javascript function to download CSV file
        downloadElement.click(); 
    }
 
}
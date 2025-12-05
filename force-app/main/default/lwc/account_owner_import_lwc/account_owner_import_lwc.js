import { LightningElement,api } from 'lwc';
import update_acc_owner from '@salesforce/apex/account_owner_import_cntrl.update_acc_owner';
export default class Account_owner_import_lwc extends LightningElement {

@api recordId
documentId

uploadcsvData(event) {
    this.documentId = event.detail.files[0].documentId;
    console.log('document value ' + this.documentId);
    console.log('record Value ' + this.recordId)

}

handle_account_owner(){

    update_acc_owner({
        documentId: this.documentId
    })
    .then(result => {
        console.log('I am in true', result)
   //     exportCSVFile( result, "Asset Salesorder") 
    })
    .catch(error => {
        console.log('I am in false',JSON.stringify(error));
    })

}

}
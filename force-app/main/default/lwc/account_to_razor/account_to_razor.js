import { LightningElement } from 'lwc';
import update_Razor_for_account from '@salesforce/apex/account_to_razor_cntrl.update_Razor_for_account';
import get_account_blank from '@salesforce/apex/account_to_razor_cntrl.get_account_blank';
import { ShowToastEvent } from 'lightning/platformShowToastEvent'; 
import { exportCSVFile } from 'c/utils';
import { CloseActionScreenEvent } from 'lightning/actions'; 
export default class Account_to_razor extends LightningElement {

    columns = [{
        label: 'Account Name',
        fieldName: 'Name',
        type: 'text'
        
    },
    {
        label: 'Industry',
        fieldName: 'Industry',
        type: 'text'
        
    },
];
account_header_for_blank = {
    account_id: "Account Id"
}
Account_header = {
    account_id: "Account Id",
    account_name: "Account Name",
    account_status: "Status"
}
    acc_id
    data = [];
    local_array = [];
    account_record_id = [];
    filesUploaded
    progress = 0;
    isProgressing = false;
    progress_bar = false;
    documentId= '';
    get acceptedCSVFormats() {
        return ['.csv'];
    }
    uploadcsvData(event) {
        this.documentId = event.detail.files[0].documentId;
        this.filesUploaded=event.detail.files[0].name;
        console.log('document value ' + this.documentId);
        console.log('document value ' + event.detail.files[0].name);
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
            this.progress_bar = true;
            this.handle_progress_bar();
            update_Razor_for_account({
                    documentId: this.documentId
                })
                .then(result => {
                    console.log('I am in true',result );
                    this.toggleProgress();
                    exportCSVFile(this.Account_header, result, "Account Process Log")
                    this.handleClose();
                })
                .catch(error => {
                    const evt = new ShowToastEvent({
                        title: 'Error',
                        message: 'Error',
                        variant: 'Error',
                    });
                    this.dispatchEvent(evt);
                    this.toggleProgress();
                    console.log('I am in false');
                })
        }
    }
    handleClose() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    handle_progress_bar(){
        if (this.isProgressing) {
            // stop
            this.isProgressing = false;
            clearInterval(this._interval);
        } else {
            // start
            this.isProgressing = true;
            // eslint-disable-next-line @lwc/lwc/no-async-operation
            this._interval = setInterval(() => {
                this.progress = this.progress === 100 ? 0 : this.progress + 5;
                this.isProgressing = this.progress === 95 ? false : true;
                if (this.isProgressing) {
                    this.isProgressing = false;
                    clearInterval(this._interval);
                }
            }, 300);
        }
    }
    isremove = false;
    closeModal() {
        this.isremove = false;
    }
    toggleProgress() {
        if (this.isProgressing) {
            // stop
            this.isProgressing = false;
            clearInterval(this._interval);
        } else {
            // start
            this.isProgressing = true;
            // eslint-disable-next-line @lwc/lwc/no-async-operation
            this._interval = setInterval(() => {
                this.progress = this.progress === 100 ? 0 : this.progress + 5;
            }, 300);
        }
    }
    exportBlankData(event){
        console.log('Inside export blank data');
       // console.log('Id---', this.recordId);
        this.progress_bar = true;
        this.handle_progress_bar();
        get_account_blank()
            .then(result => {
                console.log('I am in blank data', result)
                this.toggleProgress();
                exportCSVFile(this.account_header_for_blank, result, "Account Blank Sheet")
                this.handleClose();
            })
            .catch(error => {
                console.log('I am in false');
            })
    }
}
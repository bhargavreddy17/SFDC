import { LightningElement ,api ,track} from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import saveFiles from '@salesforce/apex/case_lwc_comp_cntrl.saveFiles';
import get_user from '@salesforce/apex/case_lwc_comp_cntrl.get_user';
// import send_email from '@salesforce/apex/case_lwc_comp_cntrl.send_email';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class Case_lwc_comp extends LightningElement {
 lot_recordid 
 Asset_recordId
 SO_recordid 
 opp_recordid 
 quote_cal_recordid
 acc_recordid
 attach_files 
 @api recordId
 @api objectApiName
 @track filesUploaded = [];
 checkbox_email
 case_id
 display_table = false
 con_id
 con_obj=false
handleload(){
    console.log('test');
    get_user()
    .then(data => {
       console.log('data',data.Id);
       this.con_id=data.Id;
    })
    .catch(error => {
       
    });
    console.log('recordId',this.recordId);
    console.log('obj',this.objectApiName);
    if(this.objectApiName =='Asset__c'){
         this.Asset_recordId = this.recordId;
    }else if(this.objectApiName =='Lot__c'){
        this.lot_recordid = this.recordId;
        console.log('obj lot',this.objectApiName);
    }else if(this.objectApiName =='Sales_Order__c'){
            this.SO_recordid = this.recordId;
    }else if(this.objectApiName =='Opportunity'){
            this.opp_recordid = this.recordId
            console.log('obj opp',this.objectApiName);
    }else if(this.objectApiName =='Quote_Calculation__c'){
            this.quote_cal_recordid = this.recordId;
    }else if(this.objectApiName =='Account'){
        this.acc_recordid = this.recordId;
}
}
handle_cancel(){
    this.dispatchEvent(new CloseActionScreenEvent());
}
handle_success(event){
    this.case_id = event.detail.id
    console.log('case id 222',JSON.stringify(this.filesUploaded));     
    this.dispatchEvent(new CloseActionScreenEvent());  
    
    if(this.filesUploaded !=''){
     saveFiles({caseId: this.case_id, filesToInsert: this.filesUploaded})
        .then(data => {
            this.showLoadingSpinner = false;
            const showSuccess = new ShowToastEvent({
                title: 'Success!!',
                message: ' Opportunity created successfully.',
                variant: 'Success',
            });
            this.dispatchEvent(showSuccess);
            this.fileNames = undefined;
            this.dispatchEvent(new CloseActionScreenEvent());
        })
        .catch(error => {
            const showError = new ShowToastEvent({
                title: 'Error!!',
                message: 'An Error occur while uploading the file.',
                variant: 'error',
            });
            this.dispatchEvent(showError);
        });
       }
       if(this.checkbox_email == true){
         console.log('checkbox_email 123',this.checkbox_email);
    //      this.send_email_to_owner();  
       }
}
handleFileChanges(event){
        let files = event.target.files;
        this.attach_files = event.target.files;
        this.display_table = false
        console.log('files ',files);
        if (files.length > 0) {
                let filesName = '';
                this.display_table = true
                for (let i = 0; i < files.length; i++) {
                    let file = files[i];
    
                    filesName = filesName + file.name + ', ';
    
                    let freader = new FileReader();
                    freader.onload = f => {
                        let base64 = 'base64,';
                        let content = freader.result.indexOf(base64) + base64.length;
                        let fileContents = freader.result.substring(content);
                        this.filesUploaded.push({
                            Title: file.name,
                            VersionData: fileContents
                        });
                        
                    };
                    freader.readAsDataURL(file);
                }
    
                this.fileNames = filesName.slice(0, -1);
            }
        }

     allSelected(event) {
                let selectedRows = this.template.querySelectorAll('lightning-input');
                for(let i = 0; i < selectedRows.length; i++) {
                    if(selectedRows[i].type === 'checkbox') {
                        selectedRows[i].checked = event.target.checked;
                    }
                }
               
            }
    singleSelected(event){
                let selectedRows = this.template.querySelectorAll('lightning-input');
            }
            
    handle_checkbox(event){
        this.checkbox_email = event.target.checked;
        console.log('checkbox_value ',this.checkbox_email);
            } 
            
    send_email_to_owner(){
        send_email({case_id: this.case_id})
        .then(data => {
            
        })
        .catch(error => {
           
        });
    }        
    }
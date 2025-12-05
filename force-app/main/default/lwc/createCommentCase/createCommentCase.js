import { LightningElement,api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
// import uploadFile from '@salesforce/apex/CaseComment_cntrl.uploadFile'
import Save_comment from '@salesforce/apex/CaseComment_cntrl.create_comment'
export default class CreateCommentCase extends LightningElement {
    @api recordId;
    fileNames = '';
    filesUploaded = [];
    togglevalue =false
    comment_body
    handlesucess(){
        console.log('test on 12');
        window.location.reload();
        console.log('test on 14');
    }
    handle_comment_change(event){
console.log(event.target.value);
this.comment_body =event.target.value;
    }
    handle_error(event){
        console.log('test',event.detail);
    }
    handle_toggle(event){
        console.log(event.detail.checked)
        this.togglevalue =event.detail.checked

    }
    handleClick(event){
        Save_comment({parentID:this.recordId,bodystring:this.comment_body ,togglevalue:this.togglevalue}).then(result =>{
            window.location.reload();
        }).catch(error => {})
    }
    fileData
    openfileUpload(event) {
        const file = event.target.files[0]
        var reader = new FileReader()
        reader.onload = () => {
            var base64 = reader.result.split(',')[1]
            this.fileData = {
                'filename': file.name,
                'base64': base64,
                'recordId': this.recordId
            }
            console.log(this.fileData)
        }
        reader.readAsDataURL(file)
        const {base64, filename, recordId} = this.fileData
        uploadFile({ base64, filename, recordId }).then(result=>{
            console.log('result',result);
            this.fileData = null
            let title = `${filename} uploaded successfully!!`
            this.toast(title)
        })
    }
    toast(title){
        const toastEvent = new ShowToastEvent({
            title, 
            variant:"success"
        })
        this.dispatchEvent(toastEvent)
    }
    
}
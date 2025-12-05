import { LightningElement,api } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';  push_to_portal
import modal from "@salesforce/resourceUrl/incmodalsize";
import { loadStyle } from "lightning/platformResourceLoader";
//import downloadjs from '@salesforce/resourceUrl/downloadjs';
import { loadScript } from 'lightning/platformResourceLoader';
import getPdfFileAsBase64String from '@salesforce/apex/get_pdf_template_cntrl.getPdfFileAsBase64String'; 
import update_template_name_on_opportunity from '@salesforce/apex/get_pdf_template_cntrl.update_template_name_on_opportunity'; 
import email_pdf from '@salesforce/apex/get_pdf_template_cntrl.email_pdf';
import update_opp_service from '@salesforce/apex/get_pdf_template_cntrl.update_opp_service';
import push_to_portal from '@salesforce/apex/get_pdf_template_cntrl.push_to_portal'; 
import get_opp_details from '@salesforce/apex/get_pdf_template_cntrl.get_opp_details';
export default class Get_pdf_template extends LightningElement {

@api recordId    
isModalOpen = false; 
fileId = false 
url = ''
page_name = ''
warning_popup = false;
warning_text = false;

    get options() {
        return [
            { label: 'Itemized Pricing', value: '1' },
            { label: 'Line Items Unpriced', value: '2' }, 
            { label: 'No Line Items', value: '3' },
            { label: 'Itemized Pricing (Value Items Only)', value: '4' },
            
        ];
    }
    hanldeload(){
        loadStyle(this, modal);
    //    loadScript(this, downloadjs)
      console.log('id ',this.recordId)
      get_opp_details({
        oppid:this.recordId    
    }).then(result => {
        console.log('opportunity details',result)
      if(result.pickup_not_found == true){
       this.warning_text = true;
      }
      if(result.contains_comma == true){
        const evt = new ShowToastEvent({
            title: "Error",
            message: "Account Name contains a comma hence to generate Quote-PDF the comma needs to be removed",
            variant: "error",
            mode: 'sticky'
        });
        this.dispatchEvent(evt);
      }
    })
    .catch(error => {
        console.log(' Error =>', error);
        console.log('only error');
    })
      
    }
    handleChange(event) {
        this.value = event.detail.value;
        console.log('value ',this.value);
    }

    closeModalmain(){
        this.dispatchEvent(new CloseActionScreenEvent());    
    }
    closeModal(){
        this.isModalOpen = false
        this.value = '';
    }
    hanlde_create_pdf(){
        if(this.value == undefined || this.value =='' ){
           const evt = new ShowToastEvent({
               title: "Error",
               message: " Please Select A PDF Type",
               variant: "error",
               mode: "dismissible",
           });
           this.dispatchEvent(evt);
   
         }
          else{ 
            let pdfname ='';
            if(this.value == '4'){
                pdfname ='Itemized Pricing Value Items Only'
            }else{
                pdfname='Itemized Pricing and other'
            }
              console.log('else');
           update_opp_service({ 
               service_name: pdfname,
               oppid:this.recordId            
           }).then(result => {
               console.log('result 62',result)
            })
           .catch(error => {
               console.log(' Error =>', error);
               console.log('only error');
           })
           
           get_opp_details({
            oppid:this.recordId    
        }).then(result => {
            console.log('opp details',result)
            if(result.pickup_not_found == true){
           this.warning_popup = true;
          }else{  
         this.open_pdf();   
         this.save_template_name_to_opp();
        }
        })
        .catch(error => {
            console.log(' Error =>', error);
            console.log('only error');
        })   
           
       }
    }
    Attach_to_Opportunity(){
        getPdfFileAsBase64String({ 
            pg_name: this.page_name,
            opp_id:this.recordId            
        }).then(result => {
            console.log(' pdf page => ', result);
            this.dispatchEvent(new CloseActionScreenEvent());   
      //      var strFile = "data:application/pdf;base64,"+result;
      //      window.download(strFile, "sample.pdf", "application/pdf");

        })
        .catch(error => {
            console.log(' Error =>', error);
            console.log('only error');
        })
    }
/*
    handle_download_to_browser(){
        Download_pdf({pg_name:this.page_name,
            opp_id:this.recordId      
         }).then(result => {
            console.log(result);
            var strFile = "data:application/pdf;base64,"+result;
            window.download(strFile, "sample.pdf", "application/pdf");
    })
    .catch(error => {
        console.log(' Error =>', error);
        console.log('only error');
    })
}
*/

    send_mail(){
        console.log('page name ',this.page_name);
        console.log('recordid ',this.recordId);
        email_pdf({
            pg_name: this.page_name,
            opp_id:this.recordId
        })
        .then(result => {
            console.log(' pdf page => ', result);
            this.dispatchEvent(new CloseActionScreenEvent()); 
           
        })
        .catch(error => {
            console.log(' Error =>', error);
        })
    }
    handle_push_to_portal(){
        push_to_portal({ 
            pg_name: this.page_name,
            opp_id:this.recordId            
        }).then(result => {
            console.log(' pdf page => ', result);
            this.dispatchEvent(new CloseActionScreenEvent());   
      //      var strFile = "data:application/pdf;base64,"+result;
      //      window.download(strFile, "sample.pdf", "application/pdf");

        })
        .catch(error => {
            console.log(' Error =>', error);
            console.log('only error');
        })
    }

    save_template_name_to_opp(){ 
        update_template_name_on_opportunity({ 
            pg_name: this.page_name,
            oppid:this.recordId            
        }).then(result => {
            console.log(' update template => ', result);
       //     this.dispatchEvent(new CloseActionScreenEvent());   
      //      var strFile = "data:application/pdf;base64,"+result;
      //      window.download(strFile, "sample.pdf", "application/pdf");

        })
        .catch(error => {
            console.log(' Error =>', error);
            console.log('only error');
        }) 
    }

    open_pdf(event){
        if(this.value == '1'){
            this.fileId = true;
            this.isModalOpen = true
            this.url = '/apex/Itemized_Pricing?opportunityIds='+this.recordId
            this.page_name = 'Itemized_Pricing';
             console.log('file name',this.page_name)
           }
           else if(this.value == '2'){
            this.fileId = true;
            this.isModalOpen = true
            this.url = '/apex/Line_Items_Unpriced?opportunityIds='+this.recordId
            this.page_name = 'Line_Items_Unpriced';
            console.log('selected first pdf')
          }
          else if(this.value == '3'){
            this.fileId = true;
            this.isModalOpen = true
            this.url = '/apex/No_Line_Items?opportunityIds='+this.recordId
            this.page_name = 'No_Line_Items';
            console.log('selected first pdf')
          }
          else if(this.value == '4'){
            this.fileId = true;
            this.isModalOpen = true
            this.url = '/apex/Itemized_Pricing_Value_Items_Only?opportunityIds='+this.recordId
            this.page_name = 'Itemized_Pricing_Value_Items_Only';
            console.log('selected first pdf')
          }
    }
    closewarningModal(){
        this.warning_popup = false;
    }

    handle_warning(){
        this.warning_popup = false;
        this.open_pdf();   
         this.save_template_name_to_opp();
    }

    handle_pickup_loc_success(){
        this.warning_text = false;
    }
}
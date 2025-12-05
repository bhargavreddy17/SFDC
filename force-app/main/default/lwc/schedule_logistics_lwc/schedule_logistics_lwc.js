import { LightningElement, api ,track} from 'lwc';
import get_pickup_address from '@salesforce/apex/schedule_logistics_lwc_cntrl.get_pickup_address';
import get_pickup_date from '@salesforce/apex/schedule_logistics_lwc_cntrl.get_pickup_date';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';  
export default class Schedule_logistics_lwc extends LightningElement { 

  get options() {
    return [
        { label: 'NONE', value: 'null' },
        { label: 'Avail Recovery', value: 'Avail Recovery' },
        { label: 'Teladvance', value: 'Teladvance' },
        { label: 'Itad USA', value: 'Itad USA' },
        
    ];
}  

@api recordId
documentId
loaded = false;
files = [];
@track fileNames = '';
filesUploaded = [];
file; 
fileContents; 
fileReader; 
content; 
fileName;
document_id_array=[];
concatenated_document_id_array=[];
pickup_date
combo_value

hanldeload(){
    console.log('Lot Id',this.recordId);

    get_pickup_date()
            .then(result => {
              console.log('date pickup',result);
              this.pickup_date = result;
            })
            .catch(error => {
              console.log('error first',error);
              
            })

                    
  }

  uploadcsvData(event)
    {    
       
        var response = JSON.stringify(event.detail.files, null, 2);
        console.log('response ',response);
        var i;
        var local_array = [];
        for(i=0;i<response.length;i++){
            if(event.detail.files[i] == null){
                break;
            }
            console.log('event_array inside loop');
    //        local_array.push(event.detail.files[i].documentId);
            this.concatenated_document_id_array.push(event.detail.files[i].documentId);
    //        console.log('local_array value ',JSON.stringify(event.detail.files[i].documentId));
    //        console.log('local_array ',JSON.stringify(local_array));           
        }
       
  //      this.document_id_array = local_array;
  //      this.concatenated_document_id_array = this.document_id_array.concat( local_array);
        console.log('concatenated_document_id_array ',JSON.stringify(this.concatenated_document_id_array));
        if(this.document_id_array != null){
            this.dispatchEvent(  
                new ShowToastEvent({  
                  title: 'Success',  
                  variant: 'success',  
                  message: 'Files Uploaded Successfully',  
                }),  
              );   
        }
    }
      
    
send_email(){
    get_pickup_address({ lot_id:this.recordId, 
                         document_ids :this.concatenated_document_id_array,
                         pickupdate: this.pickup_date })
    .then(result => {
        console.log(' Pick Up list => ', result);
        this.dispatchEvent(new CloseActionScreenEvent());
        if(result == 'Success'){
            this.dispatchEvent(  
                new ShowToastEvent({  
                  title: 'Success',  
                  variant: 'success',  
                  message: 'Email has been sent',  
                }),  
              ); 
        }
         
              if(result == 'No Pick-Up Address Found'){
                this.dispatchEvent(  
                    new ShowToastEvent({  
                      title: 'Alert',  
                      variant: 'error',  
                      message: 'No Pick-Up Address Found',  
                    }),  
                  );        
        }
        
    })
    .catch(error => {
        console.log(' Error =>', error);
        
    })
}

handle_pickup_change(event){
  console.log('date ',event.target.value);
  this.pickup_date = event.target.value;
}

}
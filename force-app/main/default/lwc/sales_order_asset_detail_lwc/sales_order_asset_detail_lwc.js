import { LightningElement,api } from 'lwc';
import asset_details from '@salesforce/apex/salesorder_asset_detail_lwc_cntrl.asset_details';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class Sales_order_asset_detail_lwc extends LightningElement {

@api recordId;

    handleload(){
    console.log('Id',this.recordId);

    asset_details({
        sales_order_id: this.recordId,
      
        

    }).then(result => {
        console.log('status', result);
        if(result == 'Empty'){
            this.showwarning();
        }else if(result == 'success'){
            this.showsuccess();
        }
      
        this.dispatchEvent(new CloseActionScreenEvent());

    })
        .catch(error => {
            console.log(' Error =>', error);

        })
    }

    showwarning() {
        // alert("Successfully Updated New Location");
        const evt = new ShowToastEvent({
            title: "Message",
            message: "Sales Order Contains Zero Assets",
            variant: "warning",
            mode: "dismissible",
        });
        this.dispatchEvent(evt);
    }
    showsuccess() {
        // alert("Successfully Updated New Location");
        const evt = new ShowToastEvent({
            title: "Message",
            message: "Report generated successfully",
            variant: "success",
            mode: "dismissible",
        });
        this.dispatchEvent(evt);
    }
}
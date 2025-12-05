import { LightningElement ,api} from 'lwc';
import get_opp_return_type from '@salesforce/apex/opportunity_echo_lwc_cntrl.get_opp_return_type';
import { NavigationMixin } from 'lightning/navigation';
import { CloseActionScreenEvent } from 'lightning/actions'; 

export default class Opportunity_echo_lwc extends NavigationMixin(LightningElement) {
    echo_recrd_type;
    opp_id;
    @api recordId

    handleload(){
        console.log('ID',this.recordId);
        get_opp_return_type({
            oppid: this.recordId
        })
        .then(result => {
            console.log('I am in true', result)
            this.echo_recrd_type = result;
        })
        .catch(error => {
            console.log('I am in false');
        })
    }

    handle_success(event){
        console.log(event.detail.id);
        this.opp_id = event.detail.id;
        this.navigation_to_opp();
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    handle_error(event){
        console.log('error aya'); 
        console.log(event.detail);
    }

    navigation_to_opp(){
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.opp_id,
                objectApiName: 'namespace__ObjectName', // objectApiName is optional
                actionName: 'view'
            }
        });
    }
    
    handle_cancel(){
        this.dispatchEvent(new CloseActionScreenEvent());

    }
    
}
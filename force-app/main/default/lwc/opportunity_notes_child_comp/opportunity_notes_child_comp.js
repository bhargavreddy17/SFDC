import { LightningElement , api } from 'lwc';

export default class Opportunity_notes_child_comp extends LightningElement {

    @api recordId;
    @api notes_details;
    record_opportunity = false;
    record_contact=false;
    record_account=false;

    
    handle_edit_note(){
        console.log('inside child handler',JSON.stringify(this.notes_details.Note_Id));
        console.log('label name json',JSON.stringify(this.notes_details.label_name));
        console.log('label name',this.notes_details.label_name);
        const selectedEvent = new CustomEvent('selected', {
            detail: {
                recordId: this.notes_details.Note_Id
                
            }
        });
        this.dispatchEvent(selectedEvent);
        console.log('at 18 after event');

    }

    handle_click_on(){
        const selectedEvent = new CustomEvent('openinnewtab', {
            detail: {
                recordId: this.notes_details.opportunity_id
                
            }
        });
        this.dispatchEvent(selectedEvent);   
    }

    handleMouseover(){
        if(this.notes_details.label_name =='Opportunity Name'){
            this.record_opportunity =true
            this.record_contact=false
            this.record_account=false;
        }
    const toolTipDiv = this.template.querySelector('div.ModelTooltip');
    toolTipDiv.style.opacity = 1;
    toolTipDiv.style.display = "block";
    // eslint-disable-next-line
    window.clearTimeout(this.delayTimeout);
    // eslint-disable-next-line @lwc/lwc/no-async-operation
    this.delayTimeout = setTimeout(() => {
        this.objRecordId = this.recordId;
    }, 50);
}

    handleMouseout() {
        const toolTipDiv = this.template.querySelector('div.ModelTooltip');
        toolTipDiv.style.opacity = 0;
        toolTipDiv.style.display = "none";
    }

    handle_click_on_creted(){

        const selectedEvent = new CustomEvent('openinnewtab', {
            detail: {
                recordId: this.notes_details.User_ids
                
            }
        });
        this.dispatchEvent(selectedEvent);
    }


}
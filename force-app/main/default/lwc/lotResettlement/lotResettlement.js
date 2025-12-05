import { LightningElement, api, track } from 'lwc';
import createResettledLot from '@salesforce/apex/LotResettleUnsettleHandler.createResettledLot';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class lotResettlement extends NavigationMixin(LightningElement) {
    @api recordId; // Current Lot ID
    @track isModalOpen = true; // Controls modal visibility

    // Close modal properly
    closeModal() {
        this.isModalOpen = false;
        this.dispatchEvent(new CloseActionScreenEvent()); // Close Quick Action properly
    }

    // Handle Unsettle Lot
    handleUnsettle() {
        createResettledLot({ lotId: this.recordId })
            .then(newLotId => {
                this.showToast('Success', 'Resettle Lot Created Successfully', 'success');
                this.navigateToNewLot(newLotId); // Redirect to the new lot
            })
            .catch(error => {
                this.showToast('Error', error.body ? error.body.message : 'Unknown Error', 'error');
            })
            .finally(() => {
                this.closeModal(); // Ensure modal closes after action
            });
    }

    // Show Toast Message
    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }

    // Redirect to the newly created Lot record
    navigateToNewLot(newLotId) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: newLotId,
                objectApiName: 'Lot__c',
                actionName: 'view'
            }
        });
    }
}
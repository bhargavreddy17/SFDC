import { LightningElement, api } from 'lwc';

export default class Add_cpu_model_lwc extends LightningElement {
    @api from_master_screen
    handle_success(event) {
        console.log('event.detail.Id', event.detail.id);
        const savemaster = new CustomEvent('savemaster', {
            detail: {
                recordid: event.detail.id,
                closecpu: false
            }
        });
        this.dispatchEvent(savemaster);
    }
    handle_cancel(event) {
        const closemaster = new CustomEvent('closemaster', {
            detail: {
                closecpu: false

            }
        });
        this.dispatchEvent(closemaster);
    }
}
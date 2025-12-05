import { LightningElement, api } from 'lwc';
import update_parent_location from '@salesforce/apex/changeparentlocation.update_parent_location';

export default class Change_parent_location extends LightningElement {

    @api locationid;
    @api parentloc;

    selectlocation(event) {

        console.log('--------', JSON.stringify(event.detail));
        this.locationid = event.detail.recordId;

    }

    parentlocation(event) {

        this.parentloc = event.detail.recordId;

    }

    setparentloc(event) {

        update_parent_location({
                locid: this.locationid,
                parentid: this.parentloc
            })
            .then(result => {
                console.log(' Asset Information => ', result);
                this.records = result;

                alert('Successfully Updated Location');

            })
            .catch(error => {
                console.log(' Error =>', error);
                this.error = error;
                alert('Location and Parent location cannot be same');
            })

    }
}
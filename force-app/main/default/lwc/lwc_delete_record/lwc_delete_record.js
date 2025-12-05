import { LightningElement, api } from 'lwc';
import { CloseActionScreenEvent } from "lightning/actions";
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import deleted_record from '@salesforce/apex/lwc_delete_record_cntrl.deleted_record'
import delete_and_save_record from '@salesforce/apex/lwc_delete_record_cntrl.save_and_delete'
export default class Lwc_delete_record extends LightningElement {

    @api objectApiName;
    @api recordId;
    @api records;
    @api objnme;
    @api nme;
    @api recid;
    @api dltby;
    @api dltdate;
    @api resn;
    rescon = false

    handleload() {
        deleted_record({
                objectname: this.objectApiName,
                recordid: this.recordId
            })
            .then(result => {
                this.records = result;
                this.objnme = result.objname
                this.nme = result.rec_name
                this.recid = result.rec_Id
                this.dltby = result.deletdby
                this.dltdate = result.deletdate
                console.log('records', this.records);
                console.log('records', this.records.objname);
                if (result.deletdbyCheck) {
                    this.rescon = false

                } else {
                    this.rescon = true
                }
            })
            .catch(error => {
                this.error = error;
            })
    }
    handlereason(event) {
        var rsn = event.detail.value;
        this.resn = rsn;
        console.log(this.resn);
        console.log(this.resn.length);
    }

    handleclick() {

        console.log(this.rescon);
        if (this.rescon === true) {
            if (this.resn.length < 6) {
                alert('Please give worthy reason');
            } else {
                delete_and_save_record({
                        objtname: this.objnme,
                        recdid: this.recid,
                        recname: this.nme,
                        dlt_by: this.dltby,
                        dlt_date: this.dltdate,
                        reasn: this.resn
                    })
                    .then(result => {

                        console.log('records', result);
                        this.dispatchEvent(new CloseActionScreenEvent());
                        console.log('required true');


                        console.log('1112');
                    })
                    .catch(error => {
                        console.log('error', error);
                        console.log('error length', error.body.pageErrors[0].message);

                        var message = '';

                        for (var j = 0; error.body.pageErrors && j < error.body.pageErrors.length; j++) {
                            message += (message.length > 0 ? '\n' : '') + error.body.pageErrors[j].message;
                        }
                        if (error.body.fieldErrors) {
                            for (var fieldError in error.body.fieldErrors) {
                                var thisFieldError = error.body.fieldErrors[fieldError];
                                for (var j = 0; j < thisFieldError.length; j++) {
                                    message += (message.length > 0 ? '\n' : '') + thisFieldError[j].message;
                                }
                            }
                        }
                        /*
                        if (message) {
                            message += (message.length > 0 ? '\n' : '') + error.body.message;
                        } else {
                            message += (message.length > 0 ? '\n' : '') + 'Unknown error';
                        } */


                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error Updating record',
                                message: message,
                                variant: 'error'
                            })
                        );
                    })
            }

        }
        if (this.rescon === false) {
            delete_and_save_record({
                    objtname: this.objnme,
                    recdid: this.recid,
                    recname: this.nme,
                    dlt_by: this.dltby,
                    dlt_date: this.dltdate,
                    reasn: this.resn
                })
                .then(result => {

                    console.log('records', result);
                    this.dispatchEvent(new CloseActionScreenEvent());
                    console.log('requred false');


                    console.log('1112');
                })
                .catch(error => {
                    console.log('1112');
                    var message = '';

                    for (var j = 0; error.body.pageErrors && j < error.body.pageErrors.length; j++) {
                        message += (message.length > 0 ? '\n' : '') + error.body.pageErrors[j].message;
                    }
                    if (error.body.fieldErrors) {
                        for (var fieldError in error.body.fieldErrors) {
                            var thisFieldError = error.body.fieldErrors[fieldError];
                            for (var j = 0; j < thisFieldError.length; j++) {
                                message += (message.length > 0 ? '\n' : '') + thisFieldError[j].message;
                            }
                        }
                    }
                    /*
                    if (message) {
                        message += (message.length > 0 ? '\n' : '') + error.body.message;
                    } else {
                        message += (message.length > 0 ? '\n' : '') + 'Unknown error';
                    } */


                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error Updating record',
                            message: message,
                            variant: 'error'
                        })
                    );

                })
        }


    }

}
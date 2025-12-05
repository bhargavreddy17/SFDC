import { LightningElement, track, api, wire } from 'lwc';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import Third_Party_COD from '@salesforce/schema/Third_Party_COD__c';
import EnsureMethod from '@salesforce/schema/Third_Party_COD__c.Erasure_Method__c';
import EnsureStatus from '@salesforce/schema/Third_Party_COD__c.Erasure_Status__c';
import insertCodToLot from '@salesforce/apex/uploadthirdPartyCodController.insertCodToLot';


export default class Uploadthirdpartylwc extends LightningElement {

    documentId;
    @api recordId;
    destructionDate;
    ensureMethodSelected;
    ensureStatusSelected;
    hddCount;
    tapeMediaCount;


    @wire(getObjectInfo, { objectApiName: Third_Party_COD })

    thirdPartyMetadata;

    // now get the industry picklist values

    @wire(getPicklistValues,

        {

            recordTypeId: '$thirdPartyMetadata.data.defaultRecordTypeId', 

            fieldApiName: EnsureMethod

        }

    )

    ensuremethod;

    @wire(getPicklistValues,

        {

            recordTypeId: '$thirdPartyMetadata.data.defaultRecordTypeId', 

            fieldApiName: EnsureStatus

        }

    )

    ensurestatus;

    // accepted parameters
    get acceptedCSVFormats()
    {
        return ['.csv'];
    }

    uploadcsvData(event)
    {
        this.documentId= event.detail.files[0].documentId;
        console.log('document value ' + this.documentId);
        console.log('record Value' + this.recordId)
    }

    handleChangeDestructionDate(event)
    {
        this.destructionDate = event.detail.value ;
    }

    handleChangeEnsureMethod(event)
    {
        this.ensureMethodSelected = event.detail.value;
    }

    handleChangeEnsureStatus(event)
    {
        this.ensureStatusSelected = event.detail.value;
    }


    handleChangeHddCount(event)
    {
        this.hddCount = event.detail.value;
    }

    handleChangeTapeMediaCount(event)
    {
        this.tapeMediaCount = event.detail.value;
    }

    handleSave()
    {
        insertCodToLot(
            {
                destructiveDate: this.destructionDate,
                ensureMethod : this.ensureMethodSelected,
                ensureStatus : this.ensureStatusSelected,
                hddCount : this.hddCount,
                tapeMediaCount : this.tapeMediaCount,
                documentId : this.documentId,
                lotId : this.recordId
            })
            .then(result =>
                {
                    console.log('I am in true');
                    this.handleClose();
                })
            .catch (error =>
                {
                    console.log('I am in false');
                })
    }

    handleClose()
    {
        const closeQA = new CustomEvent('close');
        // Dispatches the event.
        this.dispatchEvent(closeQA);
    }


}
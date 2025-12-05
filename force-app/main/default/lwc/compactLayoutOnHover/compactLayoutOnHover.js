import { LightningElement, api } from 'lwc';

export default class CompactLayoutOnHover extends LightningElement {
    @api recordId;
    @api record_type_account
    @api record_type_contact
    @api record_type_opportunity
}
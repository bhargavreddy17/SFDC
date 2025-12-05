import { LightningElement, api } from 'lwc';
import qrcode from './qrcode.js';
export default class QrCodeGeneration extends LightningElement {
    @api recordId;
    @api manufacturer
    @api modelname
    @api serialnumber
    @api location
    @api category
    @api subcategory
    @api assetname
    renderedCallback() {
        // alert(this.recordId);
        console.log(this.serialnumber)
        const qrCodeGenerated = new qrcode(0, 'H');
        let strForGenearationOfQRCode = this.recordId
        qrCodeGenerated.addData(strForGenearationOfQRCode);
        qrCodeGenerated.make();
        let element = this.template.querySelector(".qrcode2");
        element.innerHTML = qrCodeGenerated.createSvgTag({});
    }
}
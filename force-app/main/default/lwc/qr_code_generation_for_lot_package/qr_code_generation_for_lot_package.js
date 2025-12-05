import { LightningElement, api } from 'lwc';
import qrcode from './qrcode.js';
export default class Qr_code_generation_for_lot_package extends LightningElement {
    @api LotName;
    @api AccountName
    @api CreatedByName;
    @api LPName
    @api PrintDate
    renderedCallback() {
        const qrCodeGenerated = new qrcode(0, 'H');
        let strForGenearationOfQRCode = this.LPName
        qrCodeGenerated.addData(strForGenearationOfQRCode);
        qrCodeGenerated.make();
        let element = this.template.querySelector(".qrcode2");
        element.innerHTML = qrCodeGenerated.createSvgTag({});
    }
}
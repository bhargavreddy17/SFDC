import { LightningElement,api } from 'lwc';
import qrcode from './qrcode.js';
export default class Qr_code_generation_asset_label extends LightningElement {

    @api recordId
    @api Manufacturer
    @api Memory
    @api Storage
    @api part_number
    @api CPU_model
    @api Erasure_date
    @api Erasure_method
    @api Tested_by
    @api Memory_type
    @api Serial_number

    renderedCallback() {
              
               console.log('recordId',this.recordId);
               const qrCodeGenerated = new qrcode(0, 'H');
               let strForGenearationOfQRCode = this.Serial_number
               qrCodeGenerated.addData(strForGenearationOfQRCode);
               qrCodeGenerated.make();
               let element = this.template.querySelector(".qrcode2");
               element.innerHTML = qrCodeGenerated.createSvgTag({});
           }

}
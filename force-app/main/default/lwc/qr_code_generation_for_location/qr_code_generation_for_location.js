import { LightningElement, api } from 'lwc';
import qrcode from './qrcode.js';
export default class Qr_code_generation_for_location extends LightningElement {
    @api recordId;
    @api locationname
    renderedCallback() {
 /*       
        get_location_details({ loc_id:this.recordId   
        })
        .then(result => {
            console.log(' Location list => ', result);
            this.locationname = result.Name;            
        })
        .catch(error => {
            console.log(' Error =>', error);
            
        })
 */       
        console.log('recordId',this.recordId);
        const qrCodeGenerated = new qrcode(0, 'H');
        let strForGenearationOfQRCode = this.recordId
        qrCodeGenerated.addData(strForGenearationOfQRCode);
        qrCodeGenerated.make();
        let element = this.template.querySelector(".qrcode2");
        element.innerHTML = qrCodeGenerated.createSvgTag({});
    }
}
import { LightningElement, api } from "lwc";
import { loadScript } from "lightning/platformResourceLoader";
import barcode from "@salesforce/resourceUrl/barcode";

export default class Generate_barcode_latest_lwc extends LightningElement {
  @api recordId;
  @api manufacturer;
  @api memory;
  @api storage;
  @api part_number;
  @api cpu_model;
  @api erasure_date;
  @api erasure_method;
  @api tested_by;
  @api memory_type;
  @api serial_number;
  @api asset_tag;

  connectedCallback() {
    Promise.all([loadScript(this, barcode)])
      .then(() => {
              
        const canvas = this.template.querySelector('[data-id="barcode"]');
        JsBarcode(canvas, this.serial_number, {
          format: "CODE39"
        });
        JsBarcode(".barcode").init();
        if(this.asset_tag != undefined && this.asset_tag != ''){
          this.generateBarcode();
        }
      
      })
      .catch((error) => {
        window.console.log("Error " + error.body.message);
      });
  }
  renderButtons() {
    this.boolShowSpinner = false;
  }
  generateBarcode() {
    const canvas = this.template.querySelector('[data-id="barcode1"]');
    JsBarcode(canvas, this.asset_tag, {
      format: "CODE39"
    });
    JsBarcode(".barcode").init();
  }
}
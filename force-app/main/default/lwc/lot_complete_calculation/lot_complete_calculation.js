import { LightningElement, api } from 'lwc';
import CountAssetOnArchivedLot from '@salesforce/apex/lot_complete_calculation_cntrl.Lot_calculations';


export default class Lot_complete_calculation extends LightningElement {

    @api recordId;
    @api assetcounts;
    @api DDcount;
    @api acquisitioncost;
    @api inventorysales;
    @api FMV_blankcount;
    @api LotFinancialCount;
    @api labourcost;
    @api scrapvalue;
    @api totalrevenue;
    @api gppercentage;
    @api diffaqusition;
    @api diffsoldprice
    @api difflabourcost
    @api diffscrapvalue
    @api difftotalrev
    @api diffgppercen
    @api grossprfit
    @api fmvsettlement
    @api difffmv
    @api asst_wo_parent
    @api serialized_asset
    @api net_profit
    updatelot = false;
    invetarybg
    totalrevbg
    fmvbg
    labourbg
    gpperbg
    scrapbg
    display_archive_calculation = false
    display_non_archive_calculation = false


    connectedCallback() {

        
        
        CountAssetOnArchivedLot({
            recid: this.recordId,
        
            })
            .then(result => {

                console.log(' retreived archived result ', result);

                this.assetcounts = result.asstcnt
                this.DDcount = result.DDcnt
                this.acquisitioncost = result.Aqusition_cost
                this.inventorysales = result.inventory_sales_price
                this.FMV_blankcount = result.FMV_blank_count
                this.LotFinancialCount = result.LotFinCount
                this.labourcost = result.labour_cost
                this.scrapvalue = result.scrap_value
                this.totalrevenue = result.Total_Revenue
                this.fmvsettlement = result.fmv_for_settlement
                this.asst_wo_parent = result.asset_wo_parent
                this.gppercentage = result.GP_percentage
                this.grossprfit = result.grossprofit
                this.diffaqusition = result.diff_aqusition
                this.diffsoldprice = result.diff_soldprice
                this.difflabourcost = result.diff_labourcost
                this.diffscrapvalue = result.diff_scrapvalue
                this.difftotalrev = result.diff_totalrevenue
                this.diffgppercen = result.diff_gppercentage
                this.difffmv = result.diff_fmv_settle
                this.serialized_asset = result.Serialized_asset
                var local_net_profit = result.grossprofit - result.labour_cost;
                this.net_profit = local_net_profit.toFixed(2);
                if (this.diffsoldprice) {
                    this.invetarybg = 'slds-text-color_destructive'
                }
                if (this.difftotalrev) {
                    this.totalrevbg = 'slds-text-color_destructive'
                }
                if (this.difffmv) {
                    this.fmvbg = 'slds-text-color_destructive'
                }
                if (this.difflabourcost) {
                    this.labourbg = 'slds-text-color_destructive'
                }
                if (this.diffgppercen) {
                    this.gpperbg = 'slds-text-color_destructive'
                }
                if (this.diffscrapvalue) {
                    this.scrapbg = 'slds-text-color_destructive'
                }


            })
            .catch(error => {

                console.log(' Error =>', error);
                    })
        

    } 
}
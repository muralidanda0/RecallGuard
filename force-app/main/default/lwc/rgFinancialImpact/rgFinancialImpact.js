import { LightningElement } from 'lwc';
import readData from '@salesforce/apex/RGFinancialController.summarize';
export default class RgFinancialImpact extends LightningElement {

    selectedId; result; error; busy=false;
    get disabled(){return this.busy || !this.selectedId;}
    handleSelection(event){this.selectedId=event.detail.recordId;this.result=undefined;this.error=undefined;}
    async load(){
        if(this.disabled)return;
        this.busy=true;this.error=undefined;this.result=undefined;
        try{this.result=JSON.parse(await readData({recallId:this.selectedId}));}
        catch(e){this.error=e?.body?.message || e?.message || 'Unable to load data.';}
        finally{this.busy=false;}
    }

}
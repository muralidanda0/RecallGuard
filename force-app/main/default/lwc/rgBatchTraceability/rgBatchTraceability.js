import { LightningElement } from 'lwc';
import readData from '@salesforce/apex/RGWorkspaceController.trace';
export default class RgBatchTraceability extends LightningElement {

    selectedId; result; error; busy=false;
    get disabled(){return this.busy || !this.selectedId;}
    handleSelection(event){this.selectedId=event.detail.recordId;this.result=undefined;this.error=undefined;}
    async load(){
        if(this.disabled)return;
        this.busy=true;this.error=undefined;this.result=undefined;
        try{this.result=JSON.parse(await readData({batchId:this.selectedId}));}
        catch(e){this.error=e?.body?.message || e?.message || 'Unable to load data.';}
        finally{this.busy=false;}
    }

    columns=[{label:'Shipment',fieldName:'Name'},{label:'Distributor',fieldName:'distributor'},{label:'Status',fieldName:'Distribution_Status__c'},{label:'Distributed',fieldName:'Distributed_Quantity__c',type:'number'},{label:'Recovered',fieldName:'Recovered_Quantity__c',type:'number'},{label:'Outstanding',fieldName:'Outstanding_Quantity__c',type:'number'}];
    get rows(){return (this.result?.rows || []).map(r=>({...r,distributor:r.Distributor__r?.Name || '—'}));}
    get hasRows(){return this.rows.length>0;}

}
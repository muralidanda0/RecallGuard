import { LightningElement } from 'lwc';
export default class RgComplaintRegistration extends LightningElement {
    active = true;
    message = '';
    handleStatus(event) {
        if (['FINISHED','FINISHED_SCREEN'].includes(event.detail.status)) { this.active=false; this.message='Complaint registration flow completed.'; }
        else if(event.detail.status==='ERROR'){this.message='The flow reported an error. Contact your administrator if it persists.';}
    }
    get finished(){return !this.active;}
    restart(){this.message=''; this.active=true;}
}
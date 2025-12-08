/**
 * MporOtApprovalStatus - InheritMpApprovedStatus model
 *
 * @author sgandara
 */

Ext.define('CapsPay.model.timecard.InheritMpApprovedStatus', {
    extend: 'Ext.data.Model',

    fields: [
        { name: 'batchIs111MpApproved', type: 'int' },
        { name: 'clientIs111MpApproved', type: 'int' },
        { name: 'contractIs111MpApproved', type: 'int' },
        { name: 'projectIs111MpApproved', type: 'int' }
    ]
});
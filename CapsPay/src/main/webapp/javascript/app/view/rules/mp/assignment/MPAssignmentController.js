/*
 * Meal Penalty rule assignment  view controller
 * */
Ext.define('CapsPay.view.rules.mp.assignment.MPAssignmentController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.mpassignmentctrl',
    mixins:['CapsPay.util.CommonToolbarFn'],
    onMPAssignedRuleSelect:function(selModl,selectedRecord,eOpt){
    	this.lookupReference('app-mpassignmentform').loadRecord(selectedRecord[0]);
    }
});

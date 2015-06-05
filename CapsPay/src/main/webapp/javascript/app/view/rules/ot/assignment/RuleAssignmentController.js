/*
 * overtime rule assignment  view controller
 * */
Ext.define('CapsPay.view.rules.ot.assignment.RuleAssignmentController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.otruleassignmentctrl',
    mixins:['CapsPay.util.CommonToolbarFn'],
    onOTAssignedRuleSelect:function(selModl,selectedRecord,eOpt){
    	this.lookupReference('app-otassignmentform').loadRecord(selectedRecord[0]);
    }
});

/**
 * Main setup - Agent search view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.AgentSearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-eoremployee-agentsearch-viewctrl',
	parentViewController : null,
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.parentViewController.lookupReference('nfAgentNumber').setValue(selectedRecord.get('agentNumber'));
			me.parentViewController.lookupReference('nfAgentName').setValue(selectedRecord.get('agentName'));
			me.parentViewController.lookupReference('nfAgentId').setValue(selectedRecord.get('agentId'));
			// close the window
			me.getView().destroy();
		}
	},
	
	onEnterClick : function(button, e, options) {
    	if(e.getKey() == e.ENTER) { 
    		this.onAgentSearchBtnClick(button, e, options);
    	}
    },
	
    onAgentSearchBtnClick : function(btn) {
		var me = this;
		var param = me.lookupReference('agentSearchableFieldCmb').getValue();
		var paramValue = me.lookupReference('txtAgentNumber').getValue();
		var agentSearchStore = me.getStore('agentSearchList');
		if (param) {
			agentSearchStore.getProxy().setExtraParams({
					'param' : param,
					'paramValue' : paramValue
				});
			agentSearchStore.load(function(records,operation,success){
				if(success){
					if(agentSearchStore.getCount() == 0){
						Helper.showMessage('Error','No Agent found for this criteria.',null,Ext.MessageBox.ERROR);
					}
				}
			});
		}
	}
});

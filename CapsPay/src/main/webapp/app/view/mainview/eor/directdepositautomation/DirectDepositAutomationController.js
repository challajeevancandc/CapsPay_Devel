/**
 * view controller of DirectDepositAutomation view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.directdepositautomation.DirectDepositAutomationController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.eor-directdepositautomation-viewctrl',
	
	directDepositAfterViewRender : function() {
		// Write code here to populate default values in view after view render
		var me = this;
		me.populateBankAccount();
	},
	
	populateBankAccount : function() {
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var bankAccountStore = me.getStore('bankAccountList');
		bankAccountStore.getProxy().setExtraParams({
			'eorId' : eorId
		});
		bankAccountStore.load();
	},
	
	onBankSelect : function() {
		var me = this;
		var bankId = me.lookupReference('gridBankCmb').getValue();
		var directDepositStore = me.getStore('directDepositAutomationList');
		directDepositStore.removeAll();
		directDepositStore.getProxy().setExtraParams({
			'bankId' : bankId
		});
		directDepositStore.loadPage(1);
		directDepositStore.clearFilter();
	},
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
	},
	
	onGenerateDDFileBtnClick : function() {
		var me = this;
		var selectedRecord = me.lookupReference('directDepositAutomationGrid').getSelectionModel().getSelection();
		if (selectedRecord.length == 0) {
			Helper.showMessage('Error', 'No Checks have been selected.', null, Ext.MessageBox.ERROR);
			return;
		}
		if (me.lookupReference('effectiveDate').getValue() == null) {
			Helper.showMessage('Error', 'Effective Date must be selected.', null, Ext.MessageBox.ERROR);
			return;
		}
	}
});

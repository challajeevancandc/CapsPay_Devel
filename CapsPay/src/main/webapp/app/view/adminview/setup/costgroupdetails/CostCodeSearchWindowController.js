/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-costgroupdetails-costcodesearch-viewctrl',
	parentViewController : null,
	
	onCostCodeSearchRender : function() {
		var me = this;
		me.setTrackingKeys();
	},
	setTrackingKeys : function() {
		var me = this;
		var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
		if(trackingKeyRecord != undefined) {
			if(trackingKeyRecord.tk1Allow == 1) {
				me.lookupReference('tk1Name').setFieldLabel(trackingKeyRecord.tk1Name);
				me.lookupReference('tk1Column').setText(trackingKeyRecord.tk1Name);
				me.lookupReference('tk1Name').show();
				me.lookupReference('tk1Column').show();
			} else {
				me.lookupReference('tk1Name').hide();
				me.lookupReference('tk1Column').hide();
			}
			if(trackingKeyRecord.tk2Allow == 1) {
				me.lookupReference('tk2Name').setFieldLabel(trackingKeyRecord.tk2Name);
				me.lookupReference('tk2Column').setText(trackingKeyRecord.tk2Name);
				me.lookupReference('tk2Name').show();
				me.lookupReference('tk2Column').show();
			} else {
				me.lookupReference('tk2Name').hide();
				me.lookupReference('tk2Column').hide();
			}
			if(trackingKeyRecord.tk3Allow == 1) {
				me.lookupReference('tk3Name').setFieldLabel(trackingKeyRecord.tk3Name);
				me.lookupReference('tk3Column').setText(trackingKeyRecord.tk3Name);
				me.lookupReference('tk3Name').show();
				me.lookupReference('tk3Column').show();
			} else {
				me.lookupReference('tk3Name').hide();
				me.lookupReference('tk3Column').hide();
			}
			if(trackingKeyRecord.tk4Allow == 1) {
				me.lookupReference('tk4Name').setFieldLabel(trackingKeyRecord.tk4Name);
				me.lookupReference('tk4Column').setText(trackingKeyRecord.tk4Name);
				me.lookupReference('tk4Name').show();
				me.lookupReference('tk4Column').show();
			} else {
				me.lookupReference('tk4Name').hide();
				me.lookupReference('tk4Column').hide();
			}
			if(trackingKeyRecord.tk5Allow == 1) {
				me.lookupReference('tk5Name').setFieldLabel(trackingKeyRecord.tk5Name);
				me.lookupReference('tk5Column').setText(trackingKeyRecord.tk5Name);
				me.lookupReference('tk5Name').show();
				me.lookupReference('tk5Column').show();
			} else {
				me.lookupReference('tk5Name').hide();
				me.lookupReference('tk5Column').hide();
			}
		}
	},
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			me.parentViewController.lookupReference('costCodeIdField').setValue(selectedRecord.get('costCodeId'));
			me.parentViewController.lookupReference('costCodeTk1Name').setValue(selectedRecord.get('tk1Value'));
			me.parentViewController.lookupReference('descriptionField').setValue(selectedRecord.get('description'));
			me.parentViewController.lookupReference('categoryTypeField').setValue(selectedRecord.get('categoryTypeId'));
			// close the window
			me.getView().destroy();
		}
	},
	
	onEnterClick : function(button, e, options) {
		var me = this;
    	if(e.getKey() == e.ENTER) { 
    		me.onCostCodeSearchBtnClick(button, e, options);
    	}
    },
    
	onCostCodeSearchBtnClick : function(btn) {
		var me = this;
		var txtTk1Value = me.lookupReference('tk1Name');
		var costCodeSearchStore = me.getStore('costCodeSearchList');
		costCodeSearchStore.getProxy().setExtraParams({
			'tk1Value' : txtTk1Value.getValue()
		});
		costCodeSearchStore.load();
	}
});

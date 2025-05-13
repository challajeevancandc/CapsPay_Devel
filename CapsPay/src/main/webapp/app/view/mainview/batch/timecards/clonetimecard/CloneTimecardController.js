/**
 * Clone Timecard Controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.timecards.clonetimecard.CloneTimecardController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.clonetimecard-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.mainview.batch.timecards.clonetimecard.EorEmployeeCloneSSNSearch'],
	
	parentViewController : null,
	
	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.onAddClick();
		}
	},
	
	onAddClick : function() {
		var me = this;
		var txtSSN = me.lookupReference('txtSSN');
		var ssn = txtSSN.getValue();
		ssn = ssn.replace(/-/g, "");
		var regExp = /^\d{9}$/;
		if (!regExp.test(ssn)) {
			Helper.showMessage('Invalid Search', "SSN must be a valid with 9 digits.", me.getView(), Ext.MessageBox.INFO);
			txtSSN.focus();
			return;
		}
		var cloneTimecardGrid = me.lookupReference('cloneTimecardGrid');
		var cloneTimecardStore = cloneTimecardGrid.getStore();
		if (cloneTimecardStore.getCount() < 100) {
			if (!Ext.isEmpty(txtSSN.getValue())) {
				var newSSN = Ext.create('CapsPay.model.timecard.CloneTimecard', {
				});
				me.isNewRecord = true;
				newSSN.data.ssn = txtSSN.getValue();
				cloneTimecardStore.insert(cloneTimecardStore.getCount(), newSSN);
				txtSSN.setValue('');
				txtSSN.focus();
			}
		} else {
			Helper.showMessage('Error', "You cannot enter more than 100 SSN to clone the timecard", null, Ext.MessageBox.ALERT);
		}
    },
    
    deleteEntry : function(gridView, record, item, index, e, eOpts) {
    	var me = this;
    	var cloneTimecardGrid = me.lookupReference('cloneTimecardGrid');
    	var cloneTimecardGridstore = me.lookupReference('cloneTimecardGrid').getStore();
        var selection = cloneTimecardGridstore.getAt(item);
        if (selection) {
        	cloneTimecardGridstore.remove(selection);
        }
    },
    
    onCloneBtnClick : function() {
    	var me = this;
    	var cloneTimecardStore = me.lookupReference('cloneTimecardGrid').getStore();
    	if (cloneTimecardStore.getCount() < 1) {
    		Helper.showMessage('Error', "You cannot enter clone the timecard without SSN", null, Ext.MessageBox.ALERT);
    	} else {
	    	var ssnList = [];
	    	var sscn = "";
			var clientId = Helper.getClientId();
	    	for (var i = 0; i < cloneTimecardStore.getCount(); i++) {
	    		ssnList[i] = cloneTimecardStore.getData().getAt(i).get('ssn');
	    		if (sscn.length > 0)
	    			sscn += ', ';
	    		sscn += cloneTimecardStore.getData().getAt(i).get('ssn');
	    	}
	    	var paramsObject = {
	    			eorId : Helper.getEorId(),
	    			sscn : sscn,
				    clientId : clientId
			};
	    	Helper.showProgressWin("Validating the SSNs, please wait...", "Loading..");
	    	me.sendAjaxRequestForSSNCloneTimecardSearch('timecardController/ssnCloneTimecardSearch', paramsObject);
    	}
    },
    
    sendAjaxRequestForSSNCloneTimecardSearch : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000, // 120 seconds
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					Ext.MessageBox.hide();
					me.parentViewController.tempSSNCloneList = result;
					me.getView().destroy();
					var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
					if (timecardView != undefined) {
						var timecardController = timecardView.getController();
						timecardController.onCloneTimecardToMatchSSN();
					}
				} catch (ex) {
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	}
});

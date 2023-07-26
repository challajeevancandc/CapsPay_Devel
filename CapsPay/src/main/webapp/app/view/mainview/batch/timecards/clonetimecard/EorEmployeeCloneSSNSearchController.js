/**
 * Eor Employee Clone SSN Search view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.timecards.clonetimecard.EorEmployeeCloneSSNSearchController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eoremployeeclonesearch-viewctrl',

	parentViewController : null,
	timecardHeaderId : null,
	timecardType : null,
	tempList : [],

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.lookupReference('cloningSSNRef').setDisabled(false);
		}
	},
	
	onCloningBtnClick : function() {
		var me = this;
		var selectionRecord = me.lookupReference('eorEmployeeCloneSearchGrid').getSelection()[0];
		me.parentViewController.cloneSSNTimecardList.push(selectionRecord.data);
		me.onSkipBtnClick();
	},
	
	onSkipBtnClick : function() {
		var me = this;
		me.lookupReference('eorEmployeeCloneSearchGrid').getStore().removeAll();
		if (me.tempList.length > 0) {
			if (me.tempList[0].eorEmployeeSearchDto.length > 0) {
				me.lookupReference('eorEmployeeCloneSearchGrid').getStore().loadData(me.tempList[0].eorEmployeeSearchDto);
				me.lookupReference('eorEmployeeCloneSearchGrid').setTitle('No exact match on the SSN ' + me.tempList[0].ssn + '. The results below match on 7 or 8 digits');
			} else {
				me.lookupReference('eorEmployeeCloneSearchGrid').setTitle('No Employee found with this SSN ' + me.tempList[0].ssn);
			}
			me.tempList.splice(0,1);
			me.lookupReference('cloningSSNRef').setDisabled(true);
		} else {
			if( me.timecardHeaderId != null && me.timecardType != null){
				me.parentViewController.sendAjaxRequestForCloneTimecard('timecardController/cloneTimecards', me.parentViewController.cloneSSNTimecardList, me.timecardHeaderId, me.timecardType);
			}me.getView().destroy();
			
		}
	}
});
/**
 * view controller of ReportManager view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.reports.reportmanager.ReportManagerController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.reports-reportmanager-viewctrl',
	
	populateDefaultValuesRender : function() {
		// Write code here to populate default values in view
		// after view render
		var me = this;
		var reportIntervalStore = me.getStore('reportIntervalComboList');
		reportIntervalStore.load(function(records, operation, success) {
			if (success && records.length > 0) {
				me.lookupReference('gridReportIntervalCmb').setValue(5);
			}
		});
		// get list
		me.fetchReportManagerList();
	},
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.fetchReportManagerList();
	},

	onFieldValueEnter : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.fetchReportManagerList();
		}

	},
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the current form object
			/*this.currentForm = this.lookupReference(this.getView().formReference);
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);*/
		}
	},

	reportDetails : function(view, record, item, index, e, eOpts) {
		var me = this;
		var selectedRecord = me.lookupReference('reportManagerGrid').getSelectionModel().getSelection()[0].data;
		var reportAuditId = selectedRecord.reportAuditId;
		var param = {
			auditReportId : reportAuditId,
			userId : Helper.getLoginUserId()
		};
		me.sendAjaxRequestforDisplayReport('submitReportController/displaySubmitReport', param);

	},

	PostToTarget : function(data, target, url) {
		// / <summary>Posts the data to the url and the response in displayed in the Iframe with id or specified target.</summary>
		// / <param name="data" type="JSON Object">The data to post to the server. Should be in key value pairs</param>
		// / <param name="target" type="String">Can be any of the following: _parent, _top, _child, _self, _blank or the frameID</param>
		// Reuse the Form also
		try {
			var pForm = $j('#formPost');
			pForm.remove();
			pForm = $j('<Form />').attr('id', 'formPost');
			$j('body').append(pForm);

			pForm.attr('action', url).attr('method', 'GET').attr('target', target);
			if (data.batches)
				pForm.batches = JSON.stringify(data.batches);
			for ( var key in data ) {
				var hdnVar = $j('<input />').attr('name', key).attr('value', data[key]).attr('type', 'hidden');
				pForm.append(hdnVar);

			}

			setTimeout(function() {
				pForm[0].submit();
			}, 100);
		} catch (err) {
			//console.log(err);
		}
	},
	sendAjaxRequestforDisplayReport : function(serviceUrl, paramsObject) {
		var me = this;
		window.open(serviceUrl + "?auditReportId=" + paramsObject.auditReportId + "&userId=" + paramsObject.userId, "_blank");
		return;
		var win = Ext.create('Ext.window.Window', {
			title : 'Reports',
			items : [{
				xtype : 'panel',
				layout : 'fit',
				id : 'reportPanel',
				height : '100%',
				width : '100%',
				html : '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0"/></iframe>'
			}]
		});
		win.show();
		me.PostToTarget(paramsObject, "pdfiframe", serviceUrl);
		return;
	},
	fetchReportManagerList : function() {
		var me = this;
		var userId = Helper.getLoginUserId();

		var reportInterval = me.lookupReference('gridReportIntervalCmb').getValue();
		var searchOptional = me.lookupReference('gridSearchOptionCmb').getRawValue();
		var searchText = me.lookupReference('searchrfeild').getValue();
		var reportType = me.lookupReference('gridReportTypesCmb').getValue();
		var programTypes = me.lookupReference('gridProgramTypesCmb').getValue();

		var reportManagerListStore = me.getStore('reportManagerList');
		if (userId > 0) {

			reportManagerListStore.getProxy().setExtraParams({
				'userId' : userId,
				'reportInterval' : reportInterval ? reportInterval : null,
				'searchOptional' : searchOptional ? searchOptional : null,
				'searchText' : searchText ? searchText : null,
				'reportType' : reportType ? reportType : null,
				'programType' : programTypes ? programTypes : null
			});
			reportManagerListStore.load();
		} else {
			reportManagerListStore.removeAll();
		}
	}
});

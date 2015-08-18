/**
 * Main's reports - Submit reports viewcontroller
 * 
 * @author kshahu
 */

Ext.define(
		'CapsPay.view.mainview.reports.submitreports.SubmitReportController', {
			extend : 'Ext.app.ViewController',
			alias : 'controller.main-reports-submitreport-viewctrl',
			onReportComboSelect : function(cmb,record,eOpts){
				// write code here after report combo select
				this.lookupReference('fieldSetReportParameters').removeAll(true);
				// get report params based upon report code
				getReportParams(record.get('reportCode'));
			},
			getReportParams : function (reportCode){
				// get the params list based upon report code
				var rptParamsStore = Helper.getStoreObject('submitReportController/getSubmitReportParams',
				'CapsPay.model.reports.ReportParams',{reportCode : reportCode},
				false
				);
				rptParamsStore.load(function(records,operation,success){
					if(success){
						var paramsList = records;
					}
				})
				
			},
			onSubmitBtnClick : function(){
				// write code after submit button click
			}
		});

/**
 * This class is the view model for the ReportManager view of reports section in main app.
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.reports.reportmanager.ReportManagerModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.reports-reportmanager-viewmodel',
    requires:['CapsPay.model.reports.ReportManager'],
	stores:{
		reportManagerList:{
			 model:'CapsPay.model.reports.ReportManager',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'reportManagerController/getReportManagerList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},

		// for Report Interval Combo
		reportIntervalComboList : {
			fields : [ 'interval', 'intervalDescription' ],
			data : [ {
				"interval" : "TODAY",
				"intervalDescription" : "Today"
			}, {
				"interval" : "DAY_5",
				"intervalDescription" : "Last 5 days"
			}, {
				"interval" : "DAY_15",
				"intervalDescription" : "Last 15 days"
			}, {
				"interval" : "MONTH_1",
				"intervalDescription" : "Last month"
			}, {
				"interval" : "MONTH_3",
				"intervalDescription" : "Last 3 months"
			}, {
				"interval" : "YEAR_1",
				"intervalDescription" : "Last year"
			}, {
				"interval" : "ALL",
				"intervalDescription" : "All time"
			}
			// ...
			]
		},
		// for Report Search Option Combo
		reportSearchComboList : {
			fields : [ 'option', 'optionDescription' ],
			data : [ {
				"option" : "pBatch",
				"optionDescription" : "Batch"
			}, {
				"option" : "pInvoiceGroup",
				"optionDescription" : "Invoice Group"
			}, {
				"option" : "pClient",
				"optionDescription" : "Client"
			}
			// ...
			]
		},
		// for Report Types Combo
		reportTypesComboList : {
			fields : [ 'reportTypes', 'reportTypesDescription' ],
			data : [ {
				"reportTypes" : "All",
				"reportTypesDescription" : "All"
			}, {
				"reportTypes" : "USER_SUBMITTED",
				"reportTypesDescription" : "User Submitted"
			}, {
				"reportTypes" : "SCHEDULED",
				"reportTypesDescription" : "Scheduled"
			}, {
				"reportTypes" : "AUTOMATIC",
				"reportTypesDescription" : "Automatic"
			}
			// ...
			]
		},
		// for Program Types Combo
		programTypesComboList : {
			fields : [ 'programTypes', 'programTypesDescription' ],
			data : [ {
				"programTypes" : " ",
				"programTypesDescription" : "All"
			}, {
				"programTypes" : "1",
				"programTypesDescription" : "Crystal"
			}, {
				"programTypes" : "0",
				"programTypesDescription" : "Jasper"
			}
			// ...
			]
		}
	}
   
});
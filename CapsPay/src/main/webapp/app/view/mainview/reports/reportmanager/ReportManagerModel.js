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
				"interval" : "0",
				"intervalDescription" : "Today"
			}, {
				"interval" : "5",
				"intervalDescription" : "Last 5 days"
			}, {
				"interval" : "15",
				"intervalDescription" : "Last 15 days"
			}, {
				"interval" : "30",
				"intervalDescription" : "Last month"
			}, {
				"interval" : "90",
				"intervalDescription" : "Last 3 months"
			}, {
				"interval" : "365",
				"intervalDescription" : "Last year"
			}, {
				"interval" : "1",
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
				"reportTypes" : "User Submitted",
				"reportTypesDescription" : "User Submitted"
			}, {
				"reportTypes" : "Scheduled",
				"reportTypesDescription" : "Scheduled"
			}, {
				"reportTypes" : "Automatic",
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
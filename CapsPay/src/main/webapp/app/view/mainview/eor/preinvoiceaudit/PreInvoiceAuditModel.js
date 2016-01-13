/**
 * Main -> EOR - PreInvoice/audit detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.main-eor-preinvoiceaudit-viewmodel',
			requires : [ 'CapsPay.model.eor.PreInvoice',
					'CapsPay.model.setup.Office' ],
			stores : {
				preInvoiceGroupList : {
					model : 'CapsPay.model.eor.PreInvoice',
					autoLoad : false,
					autoDestroy : true,
					remoteSort : false,
					pageSize : 100,//Helper.getDefaultPageSize(),
					startIndex : 0,
					remoteFilter : false,
					proxy : {
						type : 'ajax',
						url : 'preInvoiceAuditController/getPreInvoiceAuditList',
						simpleSortMode : true,
						startParam : 'startIndex',
						limitParam : 'pageSize',
						sortParam : 'sortColumn',
						directionParam : 'sortDirection',
						actionMethods : {
							read : 'GET'
						},
						jsonData : true,
						reader : {
							type : 'json',
							rootProperty : 'data',
							totalProperty : 'total'
						}
					}
				},	
				statusList : {
					fields : [ 'status', 'statusName' ],
					data : [ {
						"status" : "Processed",
						"statusName" : "Processed"
					}, {
						"status" : "Errored",
						"statusName" : "Errored"
					}
					]
				},
				batchTypesList : {
					fields : [ 'batchType', 'batchTypeName' ],
					data : [ {
						"batchType" : "Accr-Payout",
						"batchTypeName" : "Accr-Payout"
					}, 
					{
						"batchType" : "Actors",
						"batchTypeName" : "Actors"
					}, 
					{
						"batchType" : "Adjustment",
						"batchTypeName" : "Adjustment"
					},
					{
						"batchType" : "Crew",
						"batchTypeName" : "Crew"
					},
					{
						"batchType" : "Extras",
						"batchTypeName" : "Extras"
					},
					{
						"batchType" : "FeeOnly",
						"batchTypeName" : "FeeOnly"
					},
					{
						"batchType" : "Reissue-Checks",
						"batchTypeName" : "Reissue-Checks"
					}
					]
				},
				/*preInvoiceGroupList : {
					model : 'CapsPay.model.eor.PreInvoice',
					autoLoad : false,
					autoDestroy : true,
					remoteSort : false,
					pageSize : 100,//Helper.getDefaultPageSize(),
					startIndex : 0,
					remoteFilter : true,
					sorters : [ {
						property : 'glAccount',
						direction : 'asc'
					} ],
					proxy : {
						type : 'ajax',
						url : 'glAccountController/getGLAccountList',
						simpleSortMode : true,
						startParam : 'startIndex',
						limitParam : 'pageSize',
						sortParam : 'sortColumn',
						directionParam : 'sortDirection',
						actionMethods : {
							read : 'GET'
						},
						jsonData : true,
						reader : {
							type : 'json',
							rootProperty : 'data',
							totalProperty : 'total'
						}
					}
				},*/
				preInvoiceOfficeComboList : {
					model : 'CapsPay.model.eor.PreInvoice',
					autoLoad : false,
					proxy : {
						extraParams:{
							isVirtualOffice : 1
						},
						type : 'ajax',
						url : 'officeController/getOfficeComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				timecardNoteList : {
					model : 'CapsPay.model.batch.Note',
					autoDestroy : true,
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'preInvoiceAuditController/getInvoiceNotes',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				statusList : {
					fields : [ 'status', 'statusName' ],
					data : [ {
						"status" : "1",
						"statusName" : "Processed"
					}, {
						"status" : "2",
						"statusName" : "Errored"
					}, {
						"status" : "3",
						"statusName" : "Sent to GL"
					}
					]
				},
				batchTypesList : {
					fields : [ 'batchType', 'batchTypeName' ],
					data : [ {
						"batchType" : "Accr-Payout",
						"batchTypeName" : "Accr-Payout"
					}, 
					{
						"batchType" : "Actors",
						"batchTypeName" : "Actors"
					}, 
					{
						"batchType" : "Adjustment",
						"batchTypeName" : "Adjustment"
					},
					{
						"batchType" : "Crew",
						"batchTypeName" : "Crew"
					},
					{
						"batchType" : "Extras",
						"batchTypeName" : "Extras"
					},
					{
						"batchType" : "FeeOnly",
						"batchTypeName" : "FeeOnly"
					},
					{
						"batchType" : "Reissue-Checks",
						"batchTypeName" : "Reissue-Checks"
					}
					]
				}
			}

		});
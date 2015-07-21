/**
 * Admin's setup - PaymentType detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.paymenttype.PaymentTypeDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.setup.PaymentType' ],
					alias : 'viewmodel.setup-paymenttypedetail-viewmodel',
					stores : {
						/* PaymentType store declaration */
//						setupPaymentTypeList : {
//							model : 'CapsPay.model.setup.PaymentType',
//							autoLoad : true,
//							autoDestroy : true,
//							proxy : {
//								type : 'ajax',
//								url : 'paymentTypeController/getPaymentTypeList',
//								reader : {
//									type : 'json',
//									rootProperty : ''
//								}
//							}
//						},
						setupPaymentTypeList : {
							model : 'CapsPay.model.setup.PaymentType',
							autoLoad : true,
							autoDestroy : true,
							 remoteSort:true,
							 pageSize: Helper.getDefaultPageSize(),
							 startIndex: 0,
							 remoteFilter:false,
							 sorters:[{
								 property:'description',
								 direction:'asc'
							 }],
							proxy : {
								type : 'ajax',
								url : 'paymentTypeController/getPaymentTypeList',
								simpleSortMode: true,
					            startParam: 'startIndex',
					            limitParam: 'pageSize',
					            sortParam: 'sortColumn',
					            directionParam: 'sortDirection',
					            actionMethods: {
					                read: 'GET'
					            },
					            jsonData:true,
					            reader: {
					                type: 'json',
					                rootProperty: 'data',
					                totalProperty: 'total'
					            }
							}
						},
						statusList : {
							fields:[{name:'id'},{name:'value'}],
							autoLoad : true,
							autoDestroy : true,
							data:[
							      {id:'A',value:'Active'},
							      {id:'I',value:'Inactive'}
							]
						}
					/* declaration end */
					}
				});
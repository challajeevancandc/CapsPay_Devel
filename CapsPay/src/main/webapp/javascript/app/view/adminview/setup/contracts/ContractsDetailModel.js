/**
 * This class is the view model for the set up contracts detail view  of the application.
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.contracts.ContractsDetailModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.setup.Contracts'],
    alias: 'viewmodel.setup-contractsdetail-viewmodel',
	stores:{
		/*Contracts store declaration*/
		/*setUpContractsList:{
			model:'CapsPay.model.setup.Contracts',
			 autoLoad: true,
			 //allow the grid to interact with the paging scroller by buffering
			 buffered: true,
			 remoteFilter:true,
			 remoteSort:true,
			 autoDestroy:true,
			 pageSize: Helper.getDefaultPageSize(),
			 startIndex: 0,
			 leadingBufferZone:50,
			 sorters:[{
				 property:'contractName',
				 direction:'asc'
			 }],
			 proxy: {
		            type: 'ajax',
		            url:'contractController/getContractsList',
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
		},*/
		setUpContractsList:{
			model:'CapsPay.model.setup.Contracts',
			 autoLoad: true,
			 autoDestroy:true,
			 remoteSort:true,
			 pageSize: Helper.getDefaultPageSize(),
			 startIndex: 0,
			 remoteFilter:false,
			 sorters:[{
				 property:'contractName',
				 direction:'asc'
			 }],
			 proxy: {
		            type: 'ajax',
		            url:'contractController/getContractsList',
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
		timeRoundingDayMinsList:{
			model:'CapsPay.model.system.LookUpTable',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'lookupController/getContractTypeList',
		            extraParams:{
		            	filterByParam:'TIME-ROUNDING-NUMBER'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		otRoundingMinsList:{
			model:'CapsPay.model.system.LookUpTable',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'lookupController/getContractTypeList',
		            extraParams:{
		            	filterByParam:'OT-ROUNDING-NUMBER'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		}
		/*declaration end*/
	}
});
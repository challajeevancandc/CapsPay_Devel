/**
 * This class is the view model for the PayTypeMapping detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.paytypemapping.PayTypeMappingDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-paytypemapping-viewmodel',
    requires:['CapsPay.model.system.PayTypeMapping'],
	stores:{
		systemPayTypeMapping:{
			 model:'CapsPay.model.system.PayTypeMapping',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
		//for include Gold Hrs Combo list
		inclGoldHrsInWeeklyGtyList:{
			fields: ['inclGoldHrsInWeeklyGty', 'description'],
		    data : [
		        {"inclGoldHrsInWeeklyGty":"N", "description":"Client Flag is Off"},
		        {"inclGoldHrsInWeeklyGty":"Y", "description":"Client Flag is On"}
		        //...
		    ]
		},
		//for Day Number Combo list
//		comboDayNumber:{
//			fields: ['dayNumber', 'description'],
//		    data : [
//		        {"dayNumber":"5", "description":"Days 1 - 5"},
//		        {"dayNumber":"5X", "description":"Day 5"},
//		        {"dayNumber":"6", "description":"Day 6"},
//		        {"dayNumber":"7", "description":"Day 7"}
//		        //...
//		    ]
//		}
	}
   
});
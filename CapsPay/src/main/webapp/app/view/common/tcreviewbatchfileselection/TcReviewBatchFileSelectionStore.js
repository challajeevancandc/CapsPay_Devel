Ext.define('CapsPay.view.common.tcreviewbatchfileselection.TcReviewBatchFileSelectionStore', {
    extend: 'Ext.data.Store',

    fields : [
	{name : 'fileName', type : 'string'},
	{name : 'fileReferenceId', type : 'string'}	
	]
});

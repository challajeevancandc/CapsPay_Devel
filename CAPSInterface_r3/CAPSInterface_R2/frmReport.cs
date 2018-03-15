using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Text;
using System.Windows.Forms;
using CrystalDecisions.CrystalReports.Engine;
using CrystalDecisions.Shared;
using System.Collections;


namespace ReportViewer
{
    public partial class frmReport : Form
    {
        private DataTable m_ResultTable;
        private string m_CrystalReport;
        private string m_UserId;
        private string m_Password;
        private string m_Server;
        private string m_Database;
        private string m_CommandText;
        private string m_ConnectionString;
        private string m_PrinterName;
        private Boolean m_SendDirectlyToPrinter;
        private Boolean m_AutoExport;
        private string m_ExportFolder;
        private string m_ExportFileName;

        /*
        public int Left
        {
            get { return crystalReportViewer2.Left; }
            set { crystalReportViewer2.Left = value; }
        }

        public int Top
        {
            get { return crystalReportViewer2.Top; }
            set { crystalReportViewer2.Top = value; }
        }

        public int Width
        {
            get { return crystalReportViewer2.Width; }
            set { crystalReportViewer2.Width = value; }
        }

        public int Height
        {
            get { return crystalReportViewer2.Height; }
            set { crystalReportViewer2.Height = value; }
        }
        */

        public Boolean AutoExport
        {
            get { return m_AutoExport; }
            set { m_AutoExport = value; }
        }

        public String ExportFolder
        {
            get { return m_ExportFolder; }
            set { m_ExportFolder = value; }
        }

        public String ExportFileName
        {
            get { return m_ExportFileName; }
            set { m_ExportFileName = value; }
        }

        public Boolean SendDirectlyToPrinter
        {
            get { return m_SendDirectlyToPrinter; }
            set { m_SendDirectlyToPrinter = value; }
        }

       
        public void PrintReport()
        {
            crystalReportViewer2.PrintReport();
        }
        public void ExportReport()
        {
                crystalReportViewer2.ExportReport();
        }
        public void RefreshReport()
        {
                crystalReportViewer2.RefreshReport();
        }
        public void ShowFirstPage()
        {
                crystalReportViewer2.ShowFirstPage();
        }
        public void ShowGroupTree()
        {
                crystalReportViewer2.ShowGroupTree();
        }
        public void ShowLastPage()
        {
                crystalReportViewer2.ShowLastPage();
        }
        public void ShowNextPage()
        {
                crystalReportViewer2.ShowNextPage();
        }
        public void ShowNthPage(int nPageNumber)
        {
                crystalReportViewer2.ShowNthPage(nPageNumber);
        }
        public void ShowPreviousPage()
        {
                crystalReportViewer2.ShowPreviousPage();
        }
        public void Zoom(int nZoomLevel)
        {
            crystalReportViewer2.Zoom(nZoomLevel);
        }


        public bool DisplayBackgroundEdge
        {
            get { return crystalReportViewer2.DisplayBackgroundEdge; }
            set { crystalReportViewer2.DisplayBackgroundEdge = value; }
        }
        public bool DisplayGroupTree
        {
            get { return crystalReportViewer2.DisplayGroupTree; }
            set { crystalReportViewer2.DisplayGroupTree = value; }
        }

        public bool DisplayStatusBar
        {
            get { return crystalReportViewer2.DisplayStatusBar; }
            set { crystalReportViewer2.DisplayStatusBar = value; }
        }
        public bool DisplayToolbar
        {
            get { return crystalReportViewer2.DisplayToolbar; }
            set { crystalReportViewer2.DisplayToolbar = value; }
        }
        public bool EnableDrillDown
        {
            get { return crystalReportViewer2.EnableDrillDown; }
            set { crystalReportViewer2.EnableDrillDown = value; }
        }
        public bool EnableToolTips
        {
            get { return crystalReportViewer2.EnableToolTips; }
            set { crystalReportViewer2.EnableToolTips = value; }
        }
        public bool ShowCloseButton
        {
            get { return crystalReportViewer2.ShowCloseButton; }
            set { crystalReportViewer2.ShowCloseButton = value; }
        }
        public bool ShowExportButton
        {
            get { return crystalReportViewer2.ShowExportButton; }
            set { crystalReportViewer2.ShowExportButton = value; }
        }
        public bool ShowGotoPageButton
        {
            get { return crystalReportViewer2.ShowGotoPageButton; }
            set { crystalReportViewer2.ShowGotoPageButton = value; }
        }

        public bool ShowGroupTreeButton
        {
            get { return crystalReportViewer2.ShowGroupTreeButton; }
            set { crystalReportViewer2.ShowGroupTreeButton = value; }
        }

        public bool ShowPageNavigateButtons
        {
            get { return crystalReportViewer2.ShowPageNavigateButtons; }
            set { crystalReportViewer2.ShowPageNavigateButtons = value; }
        }

        public bool ShowPrintButton
        {
            get { return crystalReportViewer2.ShowPrintButton; }
            set { crystalReportViewer2.ShowPrintButton = value; }
        }

        public bool ShowRefreshButton
        {
            get { return crystalReportViewer2.ShowRefreshButton; }
            set { crystalReportViewer2.ShowRefreshButton = value; }
        }

        public bool ShowTextSearchButton
        {
            get { return crystalReportViewer2.ShowTextSearchButton; }
            set { crystalReportViewer2.ShowTextSearchButton = value; }
        }


        public bool ShowZoomButton
        {
            get { return crystalReportViewer2.ShowZoomButton; }
            set { crystalReportViewer2.ShowZoomButton = value; }
        }

        public string PrinterName
        {
            get { return m_PrinterName; }
            set { m_PrinterName = value; }
        }

        public DataTable ResultTable
        {
            get { return m_ResultTable; }
            set { m_ResultTable = value; }
        }
        
        
        public string ConnectionString
        {
            get { return m_ConnectionString; }
            set { m_ConnectionString = value; }
        }

        public string CommandText
        {
            get { return m_CommandText; }
            set { m_CommandText = value; }
        }


        public string UserId
        {
            get { return m_UserId; }
            set { m_UserId = value; }
        }

        public string Password
        {
            get { return m_Password; }
            set { m_Password = value; }
        }

        public string Server
        {
            get { return m_Server; }
            set { m_Server = value; }
        }

        public string Database
        {
            get { return m_Database; }
            set { m_Database = value; }
        }

        public string CrystalReportName
        {
            get { return m_CrystalReport; }
            set { m_CrystalReport = value; }
        }


        public frmReport()
        {
            InitializeComponent();
        }

        public void ShowReport()
        {
            /*
            CrystalDecisions.Shared.TableLogOnInfos LogOnInfo = new TableLogOnInfos();
            CrystalDecisions.Shared.TableLogOnInfo UserInfo = new TableLogOnInfo();
            UserInfo.ConnectionInfo.UserID = "office";
            UserInfo.ConnectionInfo.Password = "harris";
            UserInfo.ConnectionInfo.DatabaseName = "accounting";
            UserInfo.ConnectionInfo.ServerName = "accounting\\sqlexpress";
            LogOnInfo.Add(UserInfo);
            crystalReportViewer2.LogOnInfo = LogOnInfo;
             * */
            CrystalDecisions.CrystalReports.Engine.ReportDocument reportDocument = new ReportDocument();


            if (m_ResultTable == null)
            {
                System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
                con.ConnectionString = m_ConnectionString;
                con.Open();
                if (con.State == ConnectionState.Open)
                {
                    System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = con;
                    cmd.CommandText = m_CommandText;
                    cmd.CommandType = CommandType.Text;
                    cmd.CommandTimeout = 120;
                    System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                    if (reader.HasRows)
                    {
                        m_ResultTable = new DataTable();
                        m_ResultTable.Load(reader);
                        if (m_ResultTable.Rows.Count > 0)
                        {
                            System.Console.WriteLine(m_ResultTable.Rows.Count);
                        }
                        reportDocument.Load(m_CrystalReport);
                    }
                    reportDocument.SetDataSource(m_ResultTable);
                    crystalReportViewer2.ReportSource = reportDocument;
                }
                con.Close();
            }
            else
            {
                reportDocument.Load(m_CrystalReport);
                reportDocument.SetDataSource(m_ResultTable);
                crystalReportViewer2.ReportSource = reportDocument;
            }
            if (PrinterName != null)
            {
                reportDocument.PrintOptions.PrinterName = PrinterName;
            }            
            this.Height = 740;
            this.Width = 1000;
            this.Top = 0;
            this.Left = 0;
            if (SendDirectlyToPrinter == true)
            {
                // reportDocument.ExportToDisk(ExportFormatType.PortableDocFormat, "c:\temp.pdf");
                reportDocument.PrintToPrinter(1, false, 1, 9999999);
                reportDocument.Close();
                reportDocument.Dispose();
                this.Close();
                this.Dispose();
            }
            else if (AutoExport == true)
            {
                String strFileOutput = ExportFolder;
                if (!strFileOutput.EndsWith("\\")) strFileOutput += "\\";
                strFileOutput += ExportFileName;
                if (!strFileOutput.ToLower().EndsWith(".pdf")) strFileOutput += ".pdf";
                if (System.IO.File.Exists(strFileOutput))
                {
                    System.IO.File.Delete(strFileOutput);
                }

                reportDocument.ExportToDisk(ExportFormatType.PortableDocFormat, strFileOutput);
                reportDocument.Close();
                reportDocument.Dispose();
                this.Close();
                this.Dispose();
            }

            //Retrieve the data using the SQL statement and existing connection
            //System.Data.OleDb.OleDbDataAdapter adoOleDbDataAdapter = new System.Data.OleDb.OleDbDataAdapter(sqlString, adoOleDbConnection);

            //Create a instance of a Dataset
            //DataSet dataSet = new DataSet();
            /*
            if (m_resultSetName.Length > 0)
            {
                //Fill the dataset with the data retrieved.  The name of the table
                //in the dataset must be the same as the table name in the report.
                adoOleDbDataAdapter.Fill(dataSet, m_resultSetName);

                //Create an instance of the strongly-typed report object
            }            
            //Pass the populated dataset to the report
            if (m_resultSetName.Length > 0) rpt.SetDataSource(dataSet);



            CrystalDecisions.CrystalReports.Engine.ParameterFieldDefinitions crParameterFieldDefinitions;
            CrystalDecisions.CrystalReports.Engine.ParameterFieldDefinition crParameterFieldDefinition;
            CrystalDecisions.Shared.ParameterValues crParameterValues = new CrystalDecisions.Shared.ParameterValues();
            CrystalDecisions.Shared.ParameterDiscreteValue crParameterDiscreteValue = new CrystalDecisions.Shared.ParameterDiscreteValue();

            crParameterDiscreteValue.Value = m_reportDate;
            crParameterFieldDefinitions = rpt.DataDefinition.ParameterFields;
            crParameterFieldDefinition = crParameterFieldDefinitions["vReportDate"];
            crParameterValues = crParameterFieldDefinition.CurrentValues;

            crParameterValues.Clear();
            crParameterValues.Add(crParameterDiscreteValue);
            crParameterFieldDefinition.ApplyCurrentValues(crParameterValues);
             * */
         }

        private void crystalReportViewer2_Load(object sender, EventArgs e)
        {
            ShowReport();
        }

        private void frmReport_Load(object sender, EventArgs e)
        {

        }
    }
}
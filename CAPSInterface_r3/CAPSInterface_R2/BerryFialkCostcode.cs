using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Text;
using System.Windows.Forms;
using System.Configuration;
using System.Data.SqlClient;
using System.Collections;
using System.Globalization;
using System.Threading;

namespace CAPSCSVInterface
{
    public partial class BarryFialkCostcode : Form
    {
        // 2016-09-10 old code is below
        // Import form = new Import();
        // Import m_TheParentForm;

        // 2016-09-10 new code is below
//        CAPSCSVInterface.frmManualInterface form = new frmManualInterface();
        CAPSCSVInterface.frmManualInterface m_TheParentForm;
        //  DataTable dt;
        DataSet ds = new DataSet();
        SqlConnection cs;
        SqlDataAdapter da = new SqlDataAdapter();
        BindingSource tablenameBS = new BindingSource();
        public int y;

        // 2013-11-13: add DataTable, get/set properties

        DataTable m_dtCostCodeInput;
        DataTable m_dtCostCodeOutput;
        DataTable m_dtProjectLocationsInput;

        public frmManualInterface TheParentForm
        {
            set
            {
                m_TheParentForm = value;
            }
        }



        public DataTable CostCodeInputTable
        {
            get
            {
                return m_dtCostCodeInput;
            }
            set
            {
                m_dtCostCodeInput = value;
                dgvIncomingCostCodes.DataSource = m_dtCostCodeInput;
            }
        }

        public DataTable CostCodeOutputTable(ref DataTable dtCostCodeOutput) 
        {
                this.m_dtCostCodeOutput = dtCostCodeOutput;
                return (m_dtCostCodeOutput);
        }

        public DataTable ProjectLocationsInputTable
        {
            get
            {
                return m_dtProjectLocationsInput;
            }
            set
            {
                m_dtProjectLocationsInput = value;
                dgvProjectLocations.DataSource = m_dtProjectLocationsInput;
            }
        }


        public BarryFialkCostcode()
        {
            InitializeComponent();
        }
        public BarryFialkCostcode(String argCon)
        {
            cs = new SqlConnection(argCon);
            InitializeComponent();
        }

        private void BarryCostcode_Load(object sender, EventArgs e)
        {
            //SqlConnection cs = new SqlConnection("Data Source=colodb; Initial Catalog = capsuniv; User Id=amlogin; Password=AM_sq1");
            /*
            da.SelectCommand = new SqlCommand("select id, [excel Cost Code],ccostcode,cstate,cltaxcd,ctierno from int_barry_costcode where userid= @suserid", cs);
            da.SelectCommand.Parameters.Add("@suserid", SqlDbType.Char).Value = form.username;
            cs.Open();
            da.Fill(ds);
            dataGridView1.DataSource = ds.Tables[0];


            da.SelectCommand.ExecuteNonQuery();
            tablenameBS.DataSource = ds.Tables[0];
            */
            txtIncomingCostCode.DataBindings.Add(new Binding("Text", tablenameBS, "excel Cost Code"));
            txtOutgoingCostCode.DataBindings.Add(new Binding("Text", tablenameBS, "ccostcode"));
            txtWorkState.DataBindings.Add(new Binding("Text", tablenameBS, "cstate"));
            txtWorkLocalCode.DataBindings.Add(new Binding("Text", tablenameBS, "cltaxcd"));
            txtTier.DataBindings.Add(new Binding("Text", tablenameBS, "ctierno"));
            // dgUpdate();
            //cs.Close();
        }

        private void FIRST_Click(object sender, EventArgs e)
        {
            dgUpdate();
            records();
            tablenameBS.MoveFirst();
        }

        private void UP_Click(object sender, EventArgs e)
        {
            dgUpdate();
            records();
            tablenameBS.MovePrevious();
        }

        private void DOWN_Click(object sender, EventArgs e)
        {
            dgUpdate();
            records();
            tablenameBS.MoveNext();
        }

        private void LAST_Click(object sender, EventArgs e)
        {
            dgUpdate();
            records();
            tablenameBS.MoveLast();
        }

        private void UPDATE_Click(object sender, EventArgs e)
        {
            /*
            da.UpdateCommand = new SqlCommand(" Update int_barry_costcode set ccostcode = @b ,cstate = @c , cltaxcd = @d ,ctierno=@ctierno where id = @id and userid  = @suserid  ", cs);
            da.UpdateCommand.Parameters.Add("@b", SqlDbType.Char).Value = txtOutgoingCostCode.Text;
            da.UpdateCommand.Parameters.Add("@c", SqlDbType.Char).Value = textBox3.Text;
            da.UpdateCommand.Parameters.Add("@d", SqlDbType.Char).Value = textBox4.Text;
            da.UpdateCommand.Parameters.Add("ctierno", SqlDbType.Char).Value = txtTier.Text;
            da.UpdateCommand.Parameters.Add("@id", SqlDbType.Int).Value = ds.Tables[0].Rows[tablenameBS.Position][0];
            da.UpdateCommand.Parameters.Add("@suserid", SqlDbType.Char).Value = form.username;

            cs.Open();
            da.UpdateCommand.ExecuteNonQuery();
            cs.Close();
            dgUpdate();
            records();
            tablenameBS.MoveNext();
            txtOutgoingCostCode.Focus();
             */
        }

        private void REFRESH_Click(object sender, EventArgs e)
        {
            //SqlConnection cs = new SqlConnection("Data Source=colodb; Initial Catalog = capsuniv; User Id=amlogin; Password=AM_sq1");
            /*
            da.SelectCommand = new SqlCommand("select id, [excel Cost Code],ccostcode,cstate,cltaxcd,ctierno from int_barry_costcode where userid= @suserid", cs);
            da.SelectCommand.Parameters.Add("@suserid", SqlDbType.Char).Value = form.username;
            cs.Open();
            ds.Clear();
            da.Fill(ds);
            dataGridView1.DataSource = ds.Tables[0];
            da.SelectCommand.ExecuteNonQuery();
            //tablenameBS.DataSource = ds.Tables[0];
            // textBox1.DataBindings.Add(new Binding("Text", tablenameBS, "a"));
            // textBox2.DataBindings.Add(new Binding("Text", tablenameBS, "b"));
            cs.Close();
             */
        }

        private void Rowno_Click(object sender, EventArgs e)
        {
            Rowno.Text = "Row " + (tablenameBS.Position + 1) + " of " + (tablenameBS.Count);
        }
        private void records()
        {
            Rowno.Text = "Record " + (tablenameBS.Position + 1) + " of " + (tablenameBS.Count);

        }


        private void dgUpdate()
        {
         //   dataGridView1.ClearSelection();
         //   dataGridView1.Rows[tablenameBS.Position].Selected = true;
        }

        private void DONE_Click(object sender, EventArgs e)
        {
            y = 1;
            // form.b = 2;
            DataTable dtOuput = (DataTable)dgvIncomingCostCodes.DataSource;
            System.Console.WriteLine("parent::cost codes rows ={0}", m_TheParentForm.dtCostCodes.Rows.Count);
            System.Console.WriteLine("cost codes rows ={0}", dtOuput.Rows.Count);
            m_TheParentForm.dtCostCodes = dtOuput.Copy();
            System.Console.WriteLine("parent::cost codes rows ={0}", m_TheParentForm.dtCostCodes.Rows.Count);
            m_TheParentForm.BarryFialkUpdate();
        }

        private void dataGridView1_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }

        private void barrycostcode_Load_1(object sender, EventArgs e)
        {
            //SqlConnection cs = new SqlConnection("Data Source=colodb; Initial Catalog = capsuniv; User Id=amlogin; Password=AM_sq1");

            // 2013-11-13: remove old SQL server references
            //da.SelectCommand = new SqlCommand("select id, [excel Cost Code],ccostcode,cstate,cltaxcd,ctierno from int_barry_costcode where userid= @suserid", cs);
            // da.SelectCommand.Parameters.Add("@suserid", SqlDbType.Char).Value = form.username;
            //cs.Open();
            //da.Fill(ds);
            //dataGridView1.DataSource = ds.Tables[0];


            //da.SelectCommand.ExecuteNonQuery();
            //tablenameBS.DataSource = ds.Tables[0];

            //textBox1.DataBindings.Add(new Binding("Text", tablenameBS, "excel Cost Code"));
            //textBox2.DataBindings.Add(new Binding("Text", tablenameBS, "ccostcode"));
            //textBox3.DataBindings.Add(new Binding("Text", tablenameBS, "cstate"));
            //textBox4.DataBindings.Add(new Binding("Text", tablenameBS, "cltaxcd"));
            //txtTier.DataBindings.Add(new Binding("Text", tablenameBS, "ctierno"));

            //dgUpdate();
            //cs.Close();
            //textBox2.Focus();

        }

        private void DONE_MouseClick(object sender, MouseEventArgs e)
        {
            /*
            y = 1;
            form.b = 2;
            Close();
            form.b = 2;
             */
//            m_ParentForm.dtCostCodes = m_dtCostCodeInput.Copy();
            this.Close();

        }

        private void textBox1_TextChanged(object sender, EventArgs e)
        {

        }

        private void LOCALCODE_Click(object sender, EventArgs e)
        {

        }

        private void label1_Click(object sender, EventArgs e)
        {

        }

        private void dgvIncomingCostCodes_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            System.Console.WriteLine("dgvIncomingCostCodes_CellClick::Row index={0}", e.RowIndex);
            txtIncomingCostCode.Text = dgvIncomingCostCodes["Excel Cost Code", e.RowIndex].Value.ToString();
            txtOutgoingCostCode.Text = dgvIncomingCostCodes["CapsPay_Cost_Code", e.RowIndex].Value.ToString();
            txtTier.Text = dgvIncomingCostCodes["Tier", e.RowIndex].Value.ToString();
            txtWorkZipCode.Text = dgvIncomingCostCodes["Project Zip", e.RowIndex].Value.ToString();
            txtWorkLocalCode.Text = dgvIncomingCostCodes["Project Local Code", e.RowIndex].Value.ToString();
            txtWorkState.Text = dgvIncomingCostCodes["Project State", e.RowIndex].Value.ToString();

        }

        private void btnSetAllTier_Click(object sender, EventArgs e)
        {
            DataTable dtInput = (DataTable) dgvIncomingCostCodes.DataSource;
            for (int i = 0; i < dtInput.Rows.Count; i++)
            {
                dtInput.Rows[i]["Tier"] = txtTier.Text.ToString().Trim();
            }
        }
    }
}



import Spec
import Agreement.Audit
import Agreement.Florida.Sales
import Agreement.Florida.Corporate
import Agreement.Florida.Employment
import Agreement.Florida.Documents
import Agreement.Federal.Withholding
import Agreement.Federal.Payroll
import Agreement.Federal.Income
import Agreement.Federal.Business
import Agreement.Federal.Special
import Agreement.Federal.Penalties
import Agreement.Federal.Alcohol
import Agreement.Composite
import Agreement.Independent.SelfEmployment
/-! All theorems that fix an answer. Building this file runs the audit: it fails if one of them is empty talk. -/
run_cmd Agreement.audit

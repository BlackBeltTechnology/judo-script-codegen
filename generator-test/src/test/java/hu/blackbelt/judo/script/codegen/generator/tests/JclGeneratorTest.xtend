package hu.blackbelt.judo.script.codegen.generator.tests

import hu.blackbelt.judo.meta.asm.support.AsmModelResourceSupport
import hu.blackbelt.judo.meta.expression.builder.jql.JqlExpressionBuilder
import hu.blackbelt.judo.meta.expression.support.ExpressionModelResourceSupport
import hu.blackbelt.judo.meta.expression.util.builder.ExpressionBuilders
import hu.blackbelt.judo.meta.measure.support.MeasureModelResourceSupport
import hu.blackbelt.judo.meta.script.adapters.asm.AsmScriptExpressionModelAdapter
import hu.blackbelt.judo.meta.script.adapters.asm.AsmScriptModelAdapter
import hu.blackbelt.judo.meta.script.binding.util.builder.BindingBuilders
import hu.blackbelt.judo.meta.script.builder.jcl.JclScriptBuilder
import hu.blackbelt.judo.script.codegen.generator.Script2JavaGenerator
import java.io.File
import org.eclipse.emf.common.util.URI
import org.junit.jupiter.api.BeforeAll
import org.junit.jupiter.api.Disabled
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestInstance
import org.slf4j.Logger
import org.slf4j.LoggerFactory

@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class JclGeneratorTest {

    var JclScriptBuilder scriptBuilder;

    val Logger logger = LoggerFactory.getLogger(JclGeneratorTest)

    @BeforeAll
    def void startTests() throws Exception {
        var asmModelResourceSupport = AsmModelResourceSupport.loadAsm(
            AsmModelResourceSupport.LoadArguments.asmLoadArgumentsBuilder().file(new File("src/test/model/asm.model")).
                uri(URI.createURI("urn:test.judo-meta-asm")).build());
        var measureModelResourceSupport = MeasureModelResourceSupport.loadMeasure(
            MeasureModelResourceSupport.LoadArguments.measureLoadArgumentsBuilder().file(
                new File("src/test/model/measure.model")).uri(URI.createURI("urn:test.judo-meta-measure")).build());
        val expressionModelResourceSupport = ExpressionModelResourceSupport.expressionModelResourceSupportBuilder().uri(
            URI.createURI("urn:test.judo-meta-expression")).build();
        val modelAdapter = new AsmScriptExpressionModelAdapter(
            asmModelResourceSupport.getResourceSet(), measureModelResourceSupport.getResourceSet());
        val expressionBuilder = new JqlExpressionBuilder(modelAdapter, expressionModelResourceSupport.resource)
        scriptBuilder = new JclScriptBuilder(expressionBuilder, new AsmScriptModelAdapter(modelAdapter));
    }

    def void generate(CharSequence body) {
        var generator = new Script2JavaGenerator;
        val typeName = ExpressionBuilders.newTypeNameBuilder().withName("Order").withNamespace(
            "northwind::_default_transferobjecttypes::entities").build;
        val binding = BindingBuilders.newOperationBindingBuilder().withTypeName(typeName).withOperationName(
            "_createCustomer").build();
        val script = scriptBuilder.createScript(body.toString, typeName, "_createCustomer")
        val generatedText = generator.generate(script, binding);
        logger.info(generatedText)
    }

    @Test
    def void testOperationCall() {
        '''
            var northwind::entities::Customer result = this._createCustomer()
        '''.generate
    }

    @Test
    def void testIntegerAssignment() {
        '''
            var northwind::types::Integer i = 0
            var northwind::types::Integer j = -10 + (1 + 3) * (4 - 2)
            var northwind::types::Integer s = 'Test'!length()
            var northwind::types::Integer c = s + 'A'!length() + j * 2
        '''.generate
    }

    @Test
    def void testStringAssignment() {
        '''
            var northwind::types::String s = 'Test'
            var northwind::types::String s2 = s + 'Test2'
        '''.generate
    }

    @Test
    def void testAttributeAssignment() {
        '''
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo()
            var northwind::services::CategoryInfo category2 = new northwind::services::CategoryInfo(categoryName = 'categoryName2')
            category.categoryName = category2.categoryName
        '''.generate
    }

    @Test
    def void testConstruct() {
        '''
        new northwind::services::CategoryInfo()
        new northwind::services::CategoryInfo(categoryName = 'categoryName')
        var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo()
        var northwind::services::CategoryInfo category2 = new northwind::services::CategoryInfo(categoryName = 'categoryName2')'''.
            generate
    }

    @Test
    def void testEmbeddedSingle() {
        '''
            var northwind::services::OrderInfo oi = new northwind::services::OrderInfo(
                comments = new northwind::services::Comment(note = 'commentText')
            )
        '''.generate
    }

    @Test
    def void assignEmbeddedSingle() {
        '''
            var northwind::services::OrderInfo oi = new northwind::services::OrderInfo();
            oi.comments += new northwind::services::Comment(note = 'commentText')
        '''.generate
    }

    @Test
    def void testCollectionDeclaration() {
        '''
            var northwind::services::OrderInfo[] orders
        '''.generate
    }

    @Test
    def void testCollectionAssign() {
        '''
            var northwind::services::OrderInfo[] orders1 = new northwind::services::OrderInfo[] { }
            var northwind::services::OrderInfo[] orders2 = new northwind::services::OrderInfo[] { new northwind::services::OrderInfo() }
        '''.generate
    }

    @Test
    def void testHeadTail() {
        '''
            var northwind::services::OrderInfo[] orders1 = new northwind::services::OrderInfo[] { }
            var northwind::services::OrderInfo order = orders1!sort()!head()
        '''.generate
    }

    @Test
    def void testCollectionSelectAll() {
        '''
            var northwind::entities::Order[] orders1 = northwind::entities::Order
        '''.generate
    }

    @Test
    def void testForSelectAll() {
        '''
            for (orders in northwind::entities::Order) { }
        '''.generate
    }

    @Test
    def void testCollectionNavigationAssign() {
        '''
            var northwind::services::CategoryInfo category
            var northwind::services::ProductInfo[] products = category.products
        '''.generate
    }

    @Test
    def void testCollectionAdd() {
        '''
            var northwind::services::OrderInfo[] orders1 = new northwind::services::OrderInfo[] { }
            var northwind::services::ShipperInfo shipper = new northwind::services::ShipperInfo()
            orders1 += new northwind::services::OrderInfo(shipper = shipper)
        '''.generate
    }

    @Test
    def void testEmbeddedMulti() {
        '''
            var northwind::services::OrderInfo oi = new northwind::services::OrderInfo(
                comments = new northwind::services::Comment[] {
                    new northwind::services::Comment(note = 'commentText1'),
                    new northwind::services::Comment(note = 'commentText2')
                }
            )
        '''.generate
    }

    @Test
    def void testAddToThis() {
        '''
            var northwind::entities::Product product = new northwind::entities::Product()
            this.items += new northwind::entities::OrderDetail(product = product)
        '''.generate
    }

    @Test
    def void testCreateWithRelationMulti() {
        '''
            var northwind::services::ProductInfo product1 = new northwind::services::ProductInfo()
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo(
                 products = new northwind::services::ProductInfo[] { product1, new northwind::services::ProductInfo() }
            )
        '''.generate
    }

    @Test
    def void testAssignCollectionReference() {
        '''
            var northwind::services::ProductInfo[] products = new northwind::services::ProductInfo[] { }
            var northwind::services::ProductInfo[] products2 = products
            products = products2
        '''.generate
    }

    @Test
    def void testAssignNavigation() {
        '''
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo()
            var northwind::entities::OrderDetail orderDetail = new northwind::entities::OrderDetail()
            category.products += orderDetail.product
        '''.generate
    }

    @Test
    def void testAddReferenceInForLoop() {
        '''
            var northwind::services::ProductInfo[] products = new northwind::services::ProductInfo[] {}
            var northwind::services::ProductInfo product1 = new northwind::services::ProductInfo()
            products += product1
            products += new northwind::services::ProductInfo()
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo()
            for (product in products) {
                category.products += product;
                category.products -= product;
            }
            var northwind::services::CategoryInfo category2 = new northwind::services::CategoryInfo()
            for (product in category.products) {
                category2.products += product
            }
        '''.generate
    }

    @Test
    def void testBoolean() {
        '''
            var northwind::types::Boolean b = true
            b = 1 < 2
            b = 'TEST'!length() >= 100
            b = 3.14 < 4
            b = 3.14 >= 2.99
            b = 'A' == 'a'!upperCase()
        '''.generate
    }

    @Test
    def void testTimestamp() {
        '''
            var northwind::types::Timestamp a = `2007-12-03T10:15:30+01:00`
        '''.generate
    }

    @Test
    def void testDate() {
        '''
            var northwind::types::Date d = `2007-12-03`
        '''.generate
    }

    @Test
    def void testTernary() {
        '''
            var northwind::types::Double d = true ? 1 : 0.5
        '''.generate
    }

    @Test
    def void testIf() {
        '''
            var northwind::types::Integer i = 0
            var northwind::types::Double j = 1.1 * 2.2 * i + 4
            if (i < j) { j = j+1 }
            if (i > j) j = j - 1
        '''.generate
    }

    @Test
    def void testKleene() {
        '''
            var northwind::types::Boolean b
            var northwind::types::Boolean a
            b = 1 < 2 and 2 > 1
            a = a implies b or a
        '''.generate
    }

    @Test
    def void testWhile() {
        '''
            var northwind::types::Integer i = 0
            var northwind::types::Double j = 1.1 * 2.2 * i + 4
            while (i != j) { j = j+1 }
        '''.generate
    }

    @Test
    def void testArithmeticTypeChange() {
        '''
            var northwind::types::Integer i = 2
            var northwind::types::Double j = i * 3.14
        '''.generate
    }

    @Test
    def void updateAttribute() {
        '''
            var northwind::services::Comment comment = new northwind::services::Comment(note = 'commentText')
            comment.note = 'commentText_modified'
        '''.generate
    }

    @Test
    def void updateRelationAttribute() {
        '''
            var northwind::entities::Product product = new northwind::entities::Product()
            product.category.categoryName = 'categoryName_modified'
            var northwind::entities::OrderDetail orderItem = new northwind::entities::OrderDetail();
            orderItem.product.category.categoryName = 'categoryName_modified2' 
        '''.generate
    }

    @Test
    def void createWithReference() {
        '''
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo(categoryName = 'categoryNameValue')
            var northwind::services::ProductInfo product = new northwind::services::ProductInfo(
                category = category
            )
        '''.generate
    }

    @Test
    def void testReferenceAddRemove() {
        '''
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo()
            var northwind::services::ProductInfo product = new northwind::services::ProductInfo()
            product.category = category
            category.products += product
            category.products += new northwind::services::ProductInfo()
            if (true) category.products -= product 
            return product
        '''.generate
    }

    @Test
    def void testReturnNew() {
        '''
            return new northwind::services::CategoryInfo()
        '''.generate
    }

    @Test
    def void testReturnObjectNavigation() {
        '''
            var northwind::services::ProductInfo product = new northwind::services::ProductInfo()
            return product.category
        '''.generate
    }

    @Test
    def void testReturnCollection() {
        '''
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo()
            var northwind::services::ProductInfo[] products
            products = category.products
            return products
        '''.generate
    }

    @Test
    def void testReturnCollectionNavigation() {
        '''
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo()
            return category.products
        '''.generate
    }

    @Test
    def void testReturnIf() {
        '''
            if (true) {
                return 1
            } else {
                return 2
            }
        '''.generate
    }

    @Test
    def void testReferenceNavigation() {
        '''
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo()
            var northwind::services::ProductInfo product = new northwind::services::ProductInfo()
            product.category.products += category
            return product
        '''.generate
    }

    @Test
    @Disabled("deprecated model")
    def void testNavigationSet() {
        '''
            var northwind::services::ProductInfo product = new northwind::services::ProductInfo()
            var northwind::services::OrderItem orderItem = new northwind::services::OrderItem()
            orderItem.product = product
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo()
            orderItem.product.category = category
            return product
        '''.generate
    }

    @Test
    def void testUnset() {
        '''
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo()
            var northwind::services::ProductInfo product = new northwind::services::ProductInfo()
            product.category = category
            unset product.category
        '''.generate
    }
    
    @Test
    def void testUnsetAttribute() {
        '''
            var northwind::services::ProductInfo product = new northwind::services::ProductInfo()
            product.productName = 'productName'
            unset product.productName
        '''.generate
    }

    @Test
    def void testDeleteInstance() {
        '''
            var northwind::services::CategoryInfo category = new northwind::services::CategoryInfo()
            delete category
        '''.generate
    }

}

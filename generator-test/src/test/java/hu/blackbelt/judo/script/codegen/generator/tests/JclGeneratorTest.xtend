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
import static org.eclipse.emf.ecore.util.builder.EcoreBuilders.*
import org.junit.jupiter.api.BeforeAll
import org.junit.jupiter.api.Disabled
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestInstance
import org.slf4j.Logger
import org.slf4j.LoggerFactory
import java.util.Arrays
import hu.blackbelt.judo.meta.asm.runtime.AsmUtils

@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class JclGeneratorTest {

    var JclScriptBuilder scriptBuilder;

    val Logger logger = LoggerFactory.getLogger(JclGeneratorTest)

    @BeforeAll
    def void startTests() throws Exception {
        var asmModelResourceSupport = AsmModelResourceSupport.asmModelResourceSupportBuilder()
                .uri(URI.createURI("asm:test"))
                .build();

        val stringType = newEDataTypeBuilder().withName("String").withInstanceClassName("java.lang.String").build();
        val doubleType = newEDataTypeBuilder().withName("Double").withInstanceClassName("java.lang.Double").build();
        val integerType = newEDataTypeBuilder().withName("Integer").withInstanceClassName("java.lang.Integer").build();         
        val timestamp = newEDataTypeBuilder().withName("Timestamp").withInstanceClassName("java.time.OffsetDateTime").build();
        val time = newEDataTypeBuilder().withName("Time").withInstanceClassName("java.time.LocalTime").build();
        val dateType = newEDataTypeBuilder().withName("Date").withInstanceClassName("java.time.LocalDate").build();
        val booleanType = newEDataTypeBuilder().withName("Boolean").withInstanceClassName("java.lang.Boolean").build(); 
        val countriesEnum = newEEnumBuilder().withName("Country").withELiterals(newEEnumLiteralBuilder().withLiteral("HU").withName("HU").withValue(0).build(),
                newEEnumLiteralBuilder().withLiteral("AT").withName("AT").withValue(1).build()).build();
        val customType = newEDataTypeBuilder().withName("GPS").withInstanceClassName("java.lang.Object").build();
                
        val types = newEPackageBuilder().withName("types")
                .withEClassifiers(stringType,doubleType,integerType, timestamp, time, dateType, booleanType, countriesEnum, customType)
                .withNsURI("http://com.example.test.type")
                .withNsPrefix("types").build();         
        val categoryRef = newEReferenceBuilder().withName("category").withLowerBound(0).withUpperBound(1).build();
        val categoryComments = newEReferenceBuilder().withName("comments").withContainment(true).withLowerBound(0).withUpperBound(-1).build();                           
        val productsRef = newEReferenceBuilder().withName("products").withLowerBound(0).withUpperBound(-1).build();
        val a1ProductsRef = newEReferenceBuilder().withName("products").withLowerBound(0).withUpperBound(-1).build();        
        val productRef = newEReferenceBuilder().withName("product").withLowerBound(0).withUpperBound(1).build();
        val categoryName = newEAttributeBuilder().withName("categoryName").withEType(stringType).build();                
        val categoryInfo = newEClassBuilder
            .withName("CategoryInfo")
            .withEStructuralFeatures(categoryName, productsRef, categoryComments)
            .build()
        val orderItem = newEClassBuilder
            .withName("OrderItem")
            .withEStructuralFeatures(productRef)
            .build()
        val order= newEClassBuilder
            .withName("Order")
            .build()            
        val orderInfo = newEClassBuilder
            .withName("OrderInfo")
            .build()            
        val productInfo = newEClassBuilder
            .withName("ProductInfo")
            .withEStructuralFeatures(
                newEAttributeBuilder().withName("productName").withEType(stringType).build(), 
                categoryRef,
                newEAttributeBuilder().withName("country").withEType(countriesEnum).build()
            )
            .build()
        val comment= newEClassBuilder
            .withName("Comment")
            .withEStructuralFeatures(
                newEAttributeBuilder().withName("note").withEType(stringType).build() )
            .build()
        
        useEReference(categoryRef).withEType(categoryInfo).withEOpposite(productsRef).build();
        useEReference(productsRef).withEType(productInfo).withEOpposite(categoryRef).build();
        useEReference(a1ProductsRef).withEType(productInfo).build();        
        useEReference(categoryComments).withEType(comment).withContainment(true).build();
        useEReference(productRef).withEType(productInfo).build();                    

        val opReturnProduct = newEOperationBuilder().withName("opReturnProduct").withEType(productInfo).withLowerBound(1).withUpperBound(1).build();
        val opReturnCategory = newEOperationBuilder().withName("opReturnCategory").withEType(categoryInfo).withLowerBound(1).withUpperBound(1).build();
        val opReturnProducts = newEOperationBuilder().withName("opReturnProducts").withEType(productInfo).withLowerBound(0).withUpperBound(-1).build();
        val opVoid = newEOperationBuilder().withName("opvoid")
                    .withEParameters(newEParameterBuilder().withName("input").withEType(productInfo).withLowerBound(0).withUpperBound(1))
                    .build()                        
        var a1 = newEClassBuilder()
                .withName("A1")
                .withEStructuralFeatures(a1ProductsRef)
                .withEOperations(
                    opVoid,
                    opReturnProduct,
                    opReturnProducts,
                    opReturnCategory
                        )
                .build();
        AsmUtils.getExtensionAnnotationByName(opReturnCategory, "outputParameterName", true).get().getDetails().put("value", "output");        
        AsmUtils.getExtensionAnnotationByName(opReturnProduct, "outputParameterName", true).get().getDetails().put("value", "output"); 
        AsmUtils.getExtensionAnnotationByName(opReturnProducts, "outputParameterName", true).get().getDetails().put("value", "output");
        AsmUtils.getExtensionAnnotationByName(opVoid, "instanceRepresentation", true).get().getDetails().put("value", "Model.A1");        
        AsmUtils.getExtensionAnnotationByName(opVoid, "bound", true).get().getDetails().put("value", "true");        

        var model = newEPackageBuilder()
                .withName("Model")
                .withNsPrefix("test")
                .withNsURI("http:///com.example.test.ecore")
                .withEClassifiers(Arrays.asList(a1, categoryInfo, productInfo, comment, orderItem, order, orderInfo))
                .withESubpackages(Arrays.asList(types))
                .build();                 
        asmModelResourceSupport.addContent(model);
        AsmUtils.addExtensionAnnotation(order, "entity", Boolean.TRUE.toString());
        AsmUtils.addExtensionAnnotation(orderInfo, "mappedEntityType", AsmUtils.getClassifierFQName(order));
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
    
    def void generate(CharSequence body, String opName) {
        var generator = new Script2JavaGenerator;
        val typeName = ExpressionBuilders.newTypeNameBuilder().withName("A1").withNamespace("Model").build;
        val binding = BindingBuilders.newOperationBindingBuilder().withTypeName(typeName).withOperationName(
            opName).build();
        val script = scriptBuilder.createScript(body.toString, typeName, opName)
        val generatedText = generator.generate(script, binding);
        logger.debug(generatedText)        
    }

    def void generate(CharSequence body) {
        generate(body, "opvoid");
    }

    @Test
    def void testOperationCall() {
        '''
            var Model::ProductInfo result = this.opReturnProduct()
        '''.generate
    }

    @Test
    def void testIntegerAssignment() {
        '''
            var Model::types::Integer i = 0
            var Model::types::Integer j = -10 + (1 + 3) * (4 - 2)
            var Model::types::Integer s = 'Test'!length()
            var Model::types::Integer c = s + 'A'!length() + j * 2
        '''.generate
    }

    @Test
    def void testStringAssignment() {
        '''
            var Model::types::String s = 'Test'
            var Model::types::String s2 = s + 'Test2'
        '''.generate
    }

    @Test
    def void testAttributeAssignment() {
        '''
            var Model::CategoryInfo category = new Model::CategoryInfo()
            var Model::CategoryInfo category2 = new Model::CategoryInfo(categoryName = 'categoryName2')
            category.categoryName = category2.categoryName
        '''.generate
    }

    @Test
    def void testConstruct() {
        '''
        new Model::CategoryInfo()
        new Model::CategoryInfo(categoryName = 'categoryName')
        var Model::CategoryInfo category = new Model::CategoryInfo()
        var Model::CategoryInfo category2 = new Model::CategoryInfo(categoryName = 'categoryName2')'''.
            generate
    }

    @Test
    def void testEmbeddedSingle() {
        '''
            var Model::CategoryInfo cat = new Model::CategoryInfo(
                comments = new Model::Comment(note = 'commentText')
            )
        '''.generate
    }

    @Test
    def void assignEmbeddedSingle() {
        '''
            var Model::CategoryInfo cat = new Model::CategoryInfo();
            cat.comments += new Model::Comment(note = 'commentText')
        '''.generate
    }

    @Test
    def void testCollectionDeclaration() {
        '''
            var Model::CategoryInfo[] cats
        '''.generate
    }

    @Test
    def void testCollectionAssign() {
        '''
            var Model::CategoryInfo[] categories1 = new Model::CategoryInfo[] { }
            var Model::CategoryInfo[] categories2 = new Model::CategoryInfo[] { new Model::CategoryInfo() }
        '''.generate
    }

    @Test
    def void testHeadTail() {
        '''
            var Model::CategoryInfo[] categories = new Model::CategoryInfo[] { }
            var Model::CategoryInfo cat = categories!sort()!head()
        '''.generate
    }

    @Test
    def void testCollectionSelectAll() {
        '''
            var Model::OrderInfo[] orders1 = Model::OrderInfo
        '''.generate
    }

    @Test
    def void testForSelectAll() {
        '''
            for (products in Model::ProductInfo) { }
        '''.generate
    }

    @Test
    def void testCollectionNavigationAssign() {
        '''
            var Model::CategoryInfo category
            var Model::ProductInfo[] products = category.products
        '''.generate
    }

    @Test
    def void testCollectionAdd() {
        '''
            var Model::ProductInfo[] products = new Model::ProductInfo[] { }
            var Model::CategoryInfo category = new Model::CategoryInfo()
            products += new Model::ProductInfo(category = category)
        '''.generate
    }

    @Test
    def void testEmbeddedMulti() {
        '''
            var Model::CategoryInfo ci = new Model::CategoryInfo(
                comments = new Model::Comment[] {
                    new Model::Comment(note = 'commentText1'),
                    new Model::Comment(note = 'commentText2')
                }
            )
        '''.generate
    }

    @Test
    def void testAddToThis() {
        '''
            var Model::CategoryInfo cat = new Model::CategoryInfo()
            this.products += new Model::ProductInfo(category = cat)
        '''.generate
    }

    @Test
    def void testCreateWithRelationMulti() {
        '''
            var Model::ProductInfo product1 = new Model::ProductInfo()
            var Model::CategoryInfo category = new Model::CategoryInfo(
                 products = new Model::ProductInfo[] { product1, new Model::ProductInfo() }
            )
        '''.generate
    }

    @Test
    def void testAssignCollectionReference() {
        '''
            var Model::ProductInfo[] products = new Model::ProductInfo[] { }
            var Model::ProductInfo[] products2 = products
            products = products2
        '''.generate
    }

    @Test
    def void testAssignNavigation() {
        '''
            var Model::CategoryInfo category = new Model::CategoryInfo()
            var Model::OrderItem orderDetail = new Model::OrderItem()
            category.products += orderDetail.product
        '''.generate
    }

    @Test
    def void testAddReferenceInForLoop() {
        '''
            var Model::ProductInfo[] products = new Model::ProductInfo[] {}
            var Model::ProductInfo product1 = new Model::ProductInfo()
            products += product1
            products += new Model::ProductInfo()
            var Model::CategoryInfo category = new Model::CategoryInfo()
            for (product in products) {
                category.products += product;
                category.products -= product;
            }
            var Model::CategoryInfo category2 = new Model::CategoryInfo()
            for (product in category.products) {
                category2.products += product
            }
        '''.generate
    }

    @Test
    def void testBoolean() {
        '''
            var Model::types::Boolean b = true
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
            var Model::types::Timestamp a = `2007-12-03T10:15:30+01:00`
        '''.generate
    }

    @Test
    def void testTime() {
        '''
            var Model::types::Time a = `10:15:30.123`
        '''.generate
    }

    @Test
    def void testDate() {
        '''
            var Model::types::Date d = `2007-12-03`
        '''.generate
    }

    @Test
    def void testTernary() {
        '''
            var Model::types::Double d = true ? 1 : 0.5
        '''.generate
    }

    @Test
    def void testIf() {
        '''
            var Model::types::Integer i = 0
            var Model::types::Double j = 1.1 * 2.2 * i + 4
            if (i < j) { j = j+1 }
            if (i > j) j = j - 1
            if (input!isDefined()) { }
            if (Model::types::Boolean!getVariable("ENVIRONMENT", "X")!isDefined()) { }
        '''.generate
    }

    @Test
    def void testKleene() {
        '''
            var Model::types::Boolean b
            var Model::types::Boolean a
            b = 1 < 2 and 2 > 1
            a = a implies b or a
        '''.generate
    }

    @Test
    def void testWhile() {
        '''
            var Model::types::Integer i = 0
            var Model::types::Double j = 1.1 * 2.2 * i + 4
            while (i != j) { j = j+1 }
        '''.generate
    }

    @Test
    def void testArithmeticTypeChange() {
        '''
            var Model::types::Integer i = 2
            var Model::types::Double j = i * 3.14
        '''.generate
    }

    @Test
    def void updateAttribute() {
        '''
            var Model::Comment comment = new Model::Comment(note = 'commentText')
            comment.note = 'commentText_modified'
        '''.generate
    }

    @Test
    def void updateRelationAttribute() {
        '''
            var Model::ProductInfo product = new Model::ProductInfo()
            product.category.categoryName = 'categoryName_modified'
            var Model::OrderItem orderItem = new Model::OrderItem();
            orderItem.product.category.categoryName = 'categoryName_modified2' 
        '''.generate
    }

    @Test
    def void createWithReference() {
        '''
            var Model::CategoryInfo category = new Model::CategoryInfo(categoryName = 'categoryNameValue')
            var Model::ProductInfo product = new Model::ProductInfo(
                category = category
            )
        '''.generate
    }

    @Test
    def void testReferenceAddRemove() {
        '''
            var Model::CategoryInfo category = new Model::CategoryInfo()
            var Model::ProductInfo product = new Model::ProductInfo()
            product.category = category
            category.products += product
            category.products += new Model::ProductInfo()
            if (true) category.products -= product 
            return product
        '''.generate("opReturnProduct")
    }

    @Test
    def void testReturnNew() {
        '''
            return new Model::ProductInfo()
        '''.generate("opReturnProduct")
    }

    @Test
    def void testReturnObjectNavigation() {
        '''
            var Model::ProductInfo product = new Model::ProductInfo()
            return product.category
        '''.generate("opReturnCategory")
    }

    @Test
    def void testReturnCollection() {
        '''
            var Model::CategoryInfo category = new Model::CategoryInfo()
            var Model::ProductInfo[] products
            products = category.products
            return products
        '''.generate("opReturnProducts")
    }

    @Test
    def void testReturnCollectionNavigation() {
        '''
            var Model::CategoryInfo category = new Model::CategoryInfo()
            return category.products
        '''.generate("opReturnProducts")
    }

    @Test
    def void testReturnIf() {
        '''
            if (true) {
                return new Model::ProductInfo()
            } else {
                return new Model::ProductInfo()
            }
        '''.generate("opReturnProduct")
    }

    @Test
    def void testReferenceNavigation() {
        '''
            var Model::CategoryInfo category = new Model::CategoryInfo()
            var Model::ProductInfo product = new Model::ProductInfo()
            product.category = category
            product.category.products += product
            return product
        '''.generate("opReturnProduct")
    }

    @Test
    @Disabled("deprecated model")
    def void testNavigationSet() {
        '''
            var Model::ProductInfo product = new Model::ProductInfo()
            var Model::OrderItem orderItem = new Model::OrderItem()
            orderItem.product = product
            var Model::CategoryInfo category = new Model::CategoryInfo()
            orderItem.product.category = category
            return product
        '''.generate("opReturnProduct")
    }

    @Test
    def void testUnset() {
        '''
            var Model::CategoryInfo category = new Model::CategoryInfo()
            var Model::ProductInfo product = new Model::ProductInfo()
            product.category = category
            unset product.category
        '''.generate
    }
    
    @Test
    def void testUnsetAttribute() {
        '''
            var Model::ProductInfo product = new Model::ProductInfo()
            product.productName = 'productName'
            unset product.productName
        '''.generate
    }
    
    @Test
    def void testObjectComparison() {
        '''
            var Model::ProductInfo product = new Model::ProductInfo()
            if (product == product) { }
        '''.generate
    }
    

    @Test
    def void testDeleteInstance() {
        '''
            var Model::CategoryInfo category = new Model::CategoryInfo()
            delete category
        '''.generate
    }
    
    @Test
    def void testEnum() {
        '''
        var Model::types::Country country = Model::types::Country#HU
        var Model::types::Country country2 = Model::types::Country#AT
        if (country != country2) {
            country = country2
        } 
        var Model::ProductInfo p = new Model::ProductInfo(country = country)
        if (p.country == Model::types::Country#AT) {
            p.country = country;
        }
        '''.generate
    }
    
    @Test
    def void testCustomType() {
        '''
            var Model::types::GPS gps 
        '''.generate
    }

}

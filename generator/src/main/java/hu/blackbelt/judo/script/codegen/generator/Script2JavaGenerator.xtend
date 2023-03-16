package hu.blackbelt.judo.script.codegen.generator

import hu.blackbelt.judo.meta.expression.AttributeSelector
import hu.blackbelt.judo.meta.expression.CollectionExpression
import hu.blackbelt.judo.meta.expression.CustomExpression
import hu.blackbelt.judo.meta.expression.DataExpression
import hu.blackbelt.judo.meta.expression.DateExpression
import hu.blackbelt.judo.meta.expression.EnumerationExpression
import hu.blackbelt.judo.meta.expression.Expression
import hu.blackbelt.judo.meta.expression.IntegerExpression
import hu.blackbelt.judo.meta.expression.LogicalExpression
import hu.blackbelt.judo.meta.expression.NumericExpression
import hu.blackbelt.judo.meta.expression.ObjectExpression
import hu.blackbelt.judo.meta.expression.ReferenceSelector
import hu.blackbelt.judo.meta.expression.StringExpression
import hu.blackbelt.judo.meta.expression.TimeExpression
import hu.blackbelt.judo.meta.expression.TimestampExpression
import hu.blackbelt.judo.meta.expression.TypeName
import hu.blackbelt.judo.meta.expression.VariableReference
import hu.blackbelt.judo.meta.expression.collection.CollectionFilterExpression
import hu.blackbelt.judo.meta.expression.collection.CollectionNavigationFromCollectionExpression
import hu.blackbelt.judo.meta.expression.collection.CollectionNavigationFromObjectExpression
import hu.blackbelt.judo.meta.expression.collection.CollectionVariableReference
import hu.blackbelt.judo.meta.expression.collection.ImmutableCollection
import hu.blackbelt.judo.meta.expression.collection.OrderByItem
import hu.blackbelt.judo.meta.expression.collection.SortExpression
import hu.blackbelt.judo.meta.expression.constant.BooleanConstant
import hu.blackbelt.judo.meta.expression.constant.DateConstant
import hu.blackbelt.judo.meta.expression.constant.DecimalConstant
import hu.blackbelt.judo.meta.expression.constant.IntegerConstant
import hu.blackbelt.judo.meta.expression.constant.Literal
import hu.blackbelt.judo.meta.expression.constant.MeasuredDecimal
import hu.blackbelt.judo.meta.expression.constant.StringConstant
import hu.blackbelt.judo.meta.expression.constant.TimeConstant
import hu.blackbelt.judo.meta.expression.constant.TimestampConstant
import hu.blackbelt.judo.meta.expression.custom.CustomVariableReference
import hu.blackbelt.judo.meta.expression.enumeration.EnumerationAttribute
import hu.blackbelt.judo.meta.expression.enumeration.EnumerationSwitchExpression
import hu.blackbelt.judo.meta.expression.enumeration.EnumerationVariableReference
import hu.blackbelt.judo.meta.expression.logical.BooleanVariableReference
import hu.blackbelt.judo.meta.expression.logical.ContainsExpression
import hu.blackbelt.judo.meta.expression.logical.DateComparison
import hu.blackbelt.judo.meta.expression.logical.DecimalComparison
import hu.blackbelt.judo.meta.expression.logical.Empty
import hu.blackbelt.judo.meta.expression.logical.EnumerationComparison
import hu.blackbelt.judo.meta.expression.logical.Exists
import hu.blackbelt.judo.meta.expression.logical.ForAll
import hu.blackbelt.judo.meta.expression.logical.IntegerComparison
import hu.blackbelt.judo.meta.expression.logical.KleeneExpression
import hu.blackbelt.judo.meta.expression.logical.Like
import hu.blackbelt.judo.meta.expression.logical.LogicalAttribute
import hu.blackbelt.judo.meta.expression.logical.Matches
import hu.blackbelt.judo.meta.expression.logical.MemberOfExpression
import hu.blackbelt.judo.meta.expression.logical.NegationExpression
import hu.blackbelt.judo.meta.expression.logical.ObjectComparison
import hu.blackbelt.judo.meta.expression.logical.StringComparison
import hu.blackbelt.judo.meta.expression.logical.TimeComparison
import hu.blackbelt.judo.meta.expression.logical.TimestampComparison
import hu.blackbelt.judo.meta.expression.logical.UndefinedComparison
import hu.blackbelt.judo.meta.expression.numeric.CountExpression
import hu.blackbelt.judo.meta.expression.numeric.DecimalAggregatedExpression
import hu.blackbelt.judo.meta.expression.numeric.DecimalArithmeticExpression
import hu.blackbelt.judo.meta.expression.numeric.DecimalAttribute
import hu.blackbelt.judo.meta.expression.numeric.DecimalOppositeExpression
import hu.blackbelt.judo.meta.expression.numeric.DecimalSwitchExpression
import hu.blackbelt.judo.meta.expression.numeric.DecimalVariableReference
import hu.blackbelt.judo.meta.expression.numeric.IntegerAggregatedExpression
import hu.blackbelt.judo.meta.expression.numeric.IntegerArithmeticExpression
import hu.blackbelt.judo.meta.expression.numeric.IntegerAttribute
import hu.blackbelt.judo.meta.expression.numeric.IntegerOppositeExpression
import hu.blackbelt.judo.meta.expression.numeric.IntegerRoundExpression
import hu.blackbelt.judo.meta.expression.numeric.IntegerSwitchExpression
import hu.blackbelt.judo.meta.expression.numeric.IntegerVariableReference
import hu.blackbelt.judo.meta.expression.numeric.Length
import hu.blackbelt.judo.meta.expression.object.ObjectNavigationExpression
import hu.blackbelt.judo.meta.expression.object.ObjectSelectorExpression
import hu.blackbelt.judo.meta.expression.object.ObjectVariableReference
import hu.blackbelt.judo.meta.expression.string.AsString
import hu.blackbelt.judo.meta.expression.string.Concatenate
import hu.blackbelt.judo.meta.expression.string.LowerCase
import hu.blackbelt.judo.meta.expression.string.Replace
import hu.blackbelt.judo.meta.expression.string.StringAggregatedExpression
import hu.blackbelt.judo.meta.expression.string.StringAttribute
import hu.blackbelt.judo.meta.expression.string.StringSwitchExpression
import hu.blackbelt.judo.meta.expression.string.StringVariableReference
import hu.blackbelt.judo.meta.expression.string.SubString
import hu.blackbelt.judo.meta.expression.string.Trim
import hu.blackbelt.judo.meta.expression.string.UpperCase
import hu.blackbelt.judo.meta.expression.temporal.DateAdditionExpression
import hu.blackbelt.judo.meta.expression.temporal.DateAggregatedExpression
import hu.blackbelt.judo.meta.expression.temporal.DateAttribute
import hu.blackbelt.judo.meta.expression.temporal.DateDifferenceExpression
import hu.blackbelt.judo.meta.expression.temporal.DateSwitchExpression
import hu.blackbelt.judo.meta.expression.temporal.DateVariableReference
import hu.blackbelt.judo.meta.expression.temporal.TimeAdditionExpression
import hu.blackbelt.judo.meta.expression.temporal.TimeAggregatedExpression
import hu.blackbelt.judo.meta.expression.temporal.TimeAttribute
import hu.blackbelt.judo.meta.expression.temporal.TimeDifferenceExpression
import hu.blackbelt.judo.meta.expression.temporal.TimeSwitchExpression
import hu.blackbelt.judo.meta.expression.temporal.TimeVariableReference
import hu.blackbelt.judo.meta.expression.temporal.TimestampAdditionExpression
import hu.blackbelt.judo.meta.expression.temporal.TimestampAggregatedExpression
import hu.blackbelt.judo.meta.expression.temporal.TimestampAttribute
import hu.blackbelt.judo.meta.expression.temporal.TimestampDifferenceExpression
import hu.blackbelt.judo.meta.expression.temporal.TimestampSwitchExpression
import hu.blackbelt.judo.meta.expression.temporal.TimestampVariableReference
import hu.blackbelt.judo.meta.expression.variable.BooleanEnvironmentVariable
import hu.blackbelt.judo.meta.expression.variable.BooleanVariable
import hu.blackbelt.judo.meta.expression.variable.CollectionVariable
import hu.blackbelt.judo.meta.expression.variable.CustomVariable
import hu.blackbelt.judo.meta.expression.variable.DateEnvironmentVariable
import hu.blackbelt.judo.meta.expression.variable.DateVariable
import hu.blackbelt.judo.meta.expression.variable.DecimalEnvironmentVariable
import hu.blackbelt.judo.meta.expression.variable.DecimalVariable
import hu.blackbelt.judo.meta.expression.variable.EnumerationVariable
import hu.blackbelt.judo.meta.expression.variable.EnvironmentVariable
import hu.blackbelt.judo.meta.expression.variable.IntegerEnvironmentVariable
import hu.blackbelt.judo.meta.expression.variable.IntegerVariable
import hu.blackbelt.judo.meta.expression.variable.LiteralEnvironmentVariable
import hu.blackbelt.judo.meta.expression.variable.MeasuredDecimalEnvironmentVariable
import hu.blackbelt.judo.meta.expression.variable.ObjectVariable
import hu.blackbelt.judo.meta.expression.variable.StringEnvironmentVariable
import hu.blackbelt.judo.meta.expression.variable.StringVariable
import hu.blackbelt.judo.meta.expression.variable.TimeEnvironmentVariable
import hu.blackbelt.judo.meta.expression.variable.TimeVariable
import hu.blackbelt.judo.meta.expression.variable.TimestampEnvironmentVariable
import hu.blackbelt.judo.meta.expression.variable.TimestampVariable
import hu.blackbelt.judo.meta.expression.variable.Variable
import hu.blackbelt.judo.meta.script.AddStatement
import hu.blackbelt.judo.meta.script.AssignStatement
import hu.blackbelt.judo.meta.script.CallStatement
import hu.blackbelt.judo.meta.script.IsAssignableExpression
import hu.blackbelt.judo.meta.script.IsCurrentActorExpression
import hu.blackbelt.judo.meta.script.NewCollection
import hu.blackbelt.judo.meta.script.NewStatement
import hu.blackbelt.judo.meta.script.NewStatementParameter
import hu.blackbelt.judo.meta.script.PrincipalExpression
import hu.blackbelt.judo.meta.script.RemoveStatement
import hu.blackbelt.judo.meta.script.Script
import hu.blackbelt.judo.meta.script.ScriptBlock
import hu.blackbelt.judo.meta.script.ScriptDeclaration
import hu.blackbelt.judo.meta.script.ScriptDeleteStatement
import hu.blackbelt.judo.meta.script.ScriptExpressionReference
import hu.blackbelt.judo.meta.script.ScriptForStatement
import hu.blackbelt.judo.meta.script.ScriptIfStatement
import hu.blackbelt.judo.meta.script.ScriptObjectSelectorExpression
import hu.blackbelt.judo.meta.script.ScriptObjectsSelectorExpression
import hu.blackbelt.judo.meta.script.ScriptReturnStatement
import hu.blackbelt.judo.meta.script.ScriptStatement
import hu.blackbelt.judo.meta.script.ScriptUnsetStatement
import hu.blackbelt.judo.meta.script.ScriptWhileStatement
import hu.blackbelt.judo.meta.script.SpawnCollectionExpression
import hu.blackbelt.judo.meta.script.SpawnExpression
import hu.blackbelt.judo.meta.script.TypeReference
import hu.blackbelt.judo.meta.script.binding.OperationBinding
import hu.blackbelt.judo.meta.script.immutable.ImmutableAwareCollectionExpression
import hu.blackbelt.judo.meta.script.immutable.ImmutableAwareObjectExpression
import hu.blackbelt.judo.meta.script.operation.BoundCollectionOperationCall
import hu.blackbelt.judo.meta.script.operation.BoundOperationCall
import hu.blackbelt.judo.meta.script.operation.ScriptOperationCall
import hu.blackbelt.judo.meta.script.operation.TypedOperationCall
import hu.blackbelt.judo.meta.script.operation.UnboundCollectionOperationCall
import hu.blackbelt.judo.meta.script.query.ComplexQueryCall
import hu.blackbelt.judo.meta.script.query.CustomTypedQueryCall
import hu.blackbelt.judo.meta.script.query.DateQueryCall
import hu.blackbelt.judo.meta.script.query.DecimalQueryCall
import hu.blackbelt.judo.meta.script.query.EnumerationQueryCall
import hu.blackbelt.judo.meta.script.query.IntegerQueryCall
import hu.blackbelt.judo.meta.script.query.LogicalQueryCall
import hu.blackbelt.judo.meta.script.query.PrimitiveQueryCall
import hu.blackbelt.judo.meta.script.query.StringQueryCall
import hu.blackbelt.judo.meta.script.query.TimeQueryCall
import hu.blackbelt.judo.meta.script.query.TimestampQueryCall
import java.math.BigDecimal
import java.math.BigInteger
import java.time.LocalDate
import java.time.LocalTime
import java.time.OffsetDateTime
import java.time.format.DateTimeFormatter
import java.util.List
import java.util.UUID
import org.slf4j.LoggerFactory

import static hu.blackbelt.judo.meta.asm.runtime.AsmUtils.safeName

class Script2JavaGenerator {

    val log = LoggerFactory.getLogger(Script2JavaGenerator)

    val divisionParameters = ', 20, java.math.RoundingMode.HALF_UP'

    def generateClassName(String operationName) {
        safeName(operationName.substring(0, 1).toUpperCase + operationName.substring(1));
    }

    def generatePackageName(TypeName typeName) {
        val tokens = typeName.namespace.split("::")
        val result = new StringBuilder();
        for (String s : tokens) {
            result.append(safeName(s))
            result.append(".")
        }
        result.append(safeName(typeName.name))
        return result.toString;
    }

    def generate(Script script, OperationBinding operationBinding) {
        val block = script.blocks.get(0)
        val result = new StringBuilder();
        result.append('''
            package «operationBinding.typeName.generatePackageName»;

            public class «operationBinding.operationName.generateClassName» extends hu.blackbelt.judo.operation.utils.AbstractGeneratedScript {

                public «operationBinding.operationName.generateClassName»() {}

                private static final org.slf4j.Logger log = org.slf4j.LoggerFactory.getLogger("hu.blackbelt.judo.script.generated."+«operationBinding.operationName.generateClassName».class.getName());

                protected void doApply(hu.blackbelt.judo.dao.api.Payload exchange, hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<hu.blackbelt.judo.dao.api.Payload> outputHolder) {
                    if (exchange == null) {
                            exchange = hu.blackbelt.judo.dao.api.Payload.empty();
                    }
                    «FOR input : script.inputs»
                        «IF input.upperBound == 1»
                            hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container> var_«input.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();
                            hu.blackbelt.judo.dao.api.Payload inputPayload = exchange.getAsPayload("«input.name»");
                            if (inputPayload == null && «input.lowerBound» > 0) {
                                throw new java.lang.RuntimeException("Empty input");
                            }
                            if (inputPayload != null) {
                                var_«input.name».value = create«IF input.isImmutable»Immutable«ENDIF»Container(asmUtils.getClassByFQName(super.getFqName("«input.typeName.namespace»", "«input.typeName.name»")).get(), inputPayload);
                            }
                        «ELSE»
                            hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<java.util.Collection<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>> var_«input.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();
                            var_«input.name».value = new java.util.ArrayList<>();
                            java.util.Collection<hu.blackbelt.judo.dao.api.Payload> inputPayload = exchange.getAsCollectionPayload("«input.name»");
                            if (inputPayload == null && «input.lowerBound» > 0) {
                                throw new java.lang.RuntimeException("Empty input");
                            }
                            if (inputPayload != null) {
                                for (hu.blackbelt.judo.dao.api.Payload p : inputPayload) {
                                    var_«input.name».value.add(create«IF input.isImmutable»Immutable«ENDIF»Container(asmUtils.getClassByFQName(super.getFqName("«input.typeName.namespace»", "«input.typeName.name»")).get(), p));
                                }
                            }
                        «ENDIF»
                    «ENDFOR»
                    hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container> var_this = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();
                    var_this.value = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container();
                    «IF script.thisInstance !== null»
                        if (exchange != null && exchange.get("__this") != null) {
                            var_this.value = createContainer(asmUtils.getClassByFQName(super.getFqName("«script.thisInstance.typeName.namespace»", "«script.thisInstance.typeName.name»")).get(), exchange.getAsPayload("__this"));
                        }
                    «ENDIF»
                    «IF script.output !== null»
                        this.outputName = "«script.output.name»";
                        this.outputLowerBound = «script.output.lowerBound»;
                        this.outputUpperBound = «script.output.upperBound»;
                    «ENDIF»
        ''')

        for (statement : block.statements) {
            result.append("/* " + statement + " */\n")
            result.append(statement.generateLog);
            result.append(statement.generateStatement)
            result.append("\n")
        }
        result.append('''
            }
        }''')

        log.debug(result.toString)
        return result.toString;
    }

    def String generateLog(ScriptStatement statement) {
        '''log.debug("«statement.toString
                                .replaceAll("\"", "\\\\\"")
                                .replaceAll("\n", "\\\\n")
                                .replaceAll("\b", "\\\\b")
                                .replaceAll("\t", "\\\\t")
                                .replaceAll("\f", "\\\\f")
                                .replaceAll("\r", "\\\\r")»");''' + "\n"
    }

    def String referenceText(ScriptExpressionReference scriptExpressionReference) {
        scriptExpressionReference.expression.expressionText
    }

    def dispatch String expressionText(NewStatementParameter parameter) {
        var expressionText = parameter.value.asPayload().wrapMeasured(parameter.unitDividend, parameter.unitDivisor, false)
        var newStatement = parameter.eContainer as NewStatement
        if (parameter.unitDividend !== null) {
            if (parameter.isIntegerType) {
                expressionText = '''«expressionText» != null ? «expressionText».toBigInteger() : «expressionText»'''
            } else {
                expressionText = '''super.getScale(super.getClass("«newStatement.namespace»", "«newStatement.name»").get(), "«parameter.name»").map(__scale -> «expressionText» != null ? «expressionText».setScale(__scale, java.math.RoundingMode.DOWN) : null).orElse(«expressionText»)'''
            }
        }
        return expressionText
    }

    def dispatch String asPayload(NewStatementParameter parameter) {
        '''"«parameter.name»", «parameter.expressionText»'''
    }

    def String asPayloadEntry(NewStatementParameter parameter) {
        '''hu.blackbelt.judo.dao.api.Payload.entry("«parameter.name»", «parameter.expressionText»)'''
    }

    def dispatch String asPayload(NewCollection statement) {
        '''
            new java.util.ArrayList<hu.blackbelt.judo.dao.api.Payload>(java.util.List.of(
                «FOR element : statement.elements SEPARATOR ',' »
                    «element.asPayload()»
                «ENDFOR»
            ))
        '''
    }

    def String newStatementText(NewStatement newStatement) {
            val fqName = '''super.getFqName("«newStatement.namespace»", "«newStatement.name»")''';
            val randomUuid = newUuid()
            '''
                ((java.util.function.Supplier<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>) () -> {
                    org.eclipse.emf.ecore.EClass clazz_«randomUuid» = asmUtils.getClassByFQName(«fqName»).get();
                    if (isMapped(clazz_«randomUuid»)) {
                        hu.blackbelt.judo.dao.api.Payload payload_«randomUuid» = dao.create(clazz_«randomUuid»,
                        «IF newStatement.parameters.empty»
                            hu.blackbelt.judo.dao.api.Payload.empty()
                        «ELSE»
                            ((java.util.function.Supplier<hu.blackbelt.judo.dao.api.Payload>) () -> {
                                java.util.Map<java.lang.String, java.lang.Object> paramMap_«randomUuid» = new java.util.LinkedHashMap<>();
                                «FOR param : newStatement.parameters»
                                paramMap_«randomUuid».put(«param.asPayload()»);
                                «ENDFOR»
                                paramMap_«randomUuid».values().removeIf(java.util.Objects::isNull);
                                return hu.blackbelt.judo.dao.api.Payload.asPayload(paramMap_«randomUuid»);
                            }).get()
                        «ENDIF»
                        , null);
                        «IF !newStatement.parameters.empty»
                            «FOR param : newStatement.parameters»
                                if (!isMappedAttribute(clazz_«randomUuid», "«param.name»") && !isMappedReference(clazz_«randomUuid», "«param.name»")) {
                                    payload_«randomUuid».put(«param.asPayload()»);
                                }
                            «ENDFOR»
                        «ENDIF»

                        write();
                        java.util.UUID uuid_«randomUuid» = payload_«randomUuid».getAs(java.util.UUID.class, idProvider.getName());
                        return createContainer(clazz_«randomUuid», payload_«randomUuid»);
                    } else {
                        hu.blackbelt.judo.dao.api.Payload payload_«randomUuid» =
                        «IF newStatement.parameters.empty»
                            hu.blackbelt.judo.dao.api.Payload.empty()
                        «ELSE»
                            hu.blackbelt.judo.dao.api.Payload.map(
                            «FOR param : newStatement.parameters SEPARATOR ', '»
                                «param.asPayloadEntry()»
                            «ENDFOR»
                            )
                        «ENDIF»;
                        return createContainer(clazz_«randomUuid», payload_«randomUuid»);
                    }
                }).get()
            '''
    }

    def newUuid() {
        UUID.randomUUID.toString.replaceAll("-", "")
    }

    def dispatch String asPayload(NewStatement newStatement) {
        '''«newStatement.newStatementText()».getPayload()'''
    }

    def dispatch String expressionText(NewStatement newStatement) {
        return newStatementText(newStatement);
    }

    def dispatch String expressionText(NewCollection newCollection) {
        '''
            ((java.util.function.Supplier<java.util.Collection<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>>) () -> {
                java.util.Collection<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container> result = new java.util.ArrayList<>();
                «FOR elem : newCollection.elements»
                    result.add(«elem.expressionText»);
                «ENDFOR»
                return result;
            }).get()
        '''
    }

    def dispatch String expressionText(ImmutableCollection exp) {
        '''super.containersForAll("«exp.elementName.namespace»", "«exp.elementName.name»")'''
    }

    def dispatch String expressionText(Expression expression) {
        expression.generationError
    }

    def dispatch String expressionText(ScriptOperationCall operationCall) {
        val operationFqName = '''super.replaceSeparator(java.lang.String.format("%s::%s#%s", "«operationCall.namespace»", "«operationCall.name»", "«operationCall.operationName»"))'''
        val operationCallParam = operationCall.input
        val uuid = newUuid()
        val collection = operationCall instanceof BoundCollectionOperationCall ||
            operationCall instanceof UnboundCollectionOperationCall
        val returnType = collection ? "java.util.Collection<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>" : "hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container"
        '''
            ((java.util.function.Supplier<«returnType»>) () -> {
             hu.blackbelt.judo.dao.api.Payload payload_«uuid» = hu.blackbelt.judo.dao.api.Payload.empty();
            «IF operationCallParam !== null»
                payload_«uuid».put("«operationCallParam.name»", «operationCallParam.value.asPayload()»);
            «ENDIF»
            «IF operationCall instanceof BoundOperationCall /* add this' id */»
                hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container c_«uuid» = «operationCall.subject.expressionText»;
                payload_«uuid».put(IDENTIFIER, c_«uuid».getId());
                payload_«uuid».put(ENTITY_TYPE, c_«uuid».containerPayloadGetAs(java.lang.String.class, ENTITY_TYPE));
                payload_«uuid».put("__this", c_«uuid».getPayload());
            «ENDIF»
            java.util.Map<java.lang.String, java.lang.Object> callResult_«uuid» = dispatcher.callOperation(«operationFqName», payload_«uuid»);
            write();
            «returnType» container_«uuid»;
            «IF operationCall instanceof TypedOperationCall»
                hu.blackbelt.judo.dao.api.Payload result_«uuid» = hu.blackbelt.judo.dao.api.Payload.asPayload(callResult_«uuid»);
                «IF !collection»
                    container_«uuid» = createContainer(
                    asmUtils.getClassByFQName(super.getFqName("«operationCall.typeName.namespace»", "«operationCall.typeName.name»")).get(),
                    result_«uuid».getAsPayload("«operationCall.outputName»"));
                «ELSE»
                    container_«uuid» = new java.util.ArrayList<>();
                    for (hu.blackbelt.judo.dao.api.Payload p_«uuid» : result_«uuid».getAsCollectionPayload("«operationCall.outputName»")) {
                        container_«uuid».add(
                            createContainer(asmUtils.getClassByFQName(super.getFqName("«operationCall.typeName.namespace»", "«operationCall.typeName.name»")).get(), p_«uuid»)
                        );
                    }
                «ENDIF»
            «ELSE»
                container_«uuid» = «IF !collection»createContainer(null, null)«ELSE»new java.util.LinkedHashSet<>(java.util.Arrays.asList(createContainer(null, null)))«ENDIF»;
            «ENDIF»

            return container_«uuid»;
            }).get()
        '''
    }

    def dispatch String expressionText(IntegerQueryCall queryCall) {
        '''«primitiveQueryCall(typeof(BigInteger), queryCall)»'''
    }

    def dispatch String expressionText(DecimalQueryCall queryCall) {
        '''«primitiveQueryCall(typeof(BigDecimal), queryCall)»'''
    }

    def dispatch String expressionText(LogicalQueryCall queryCall) {
        '''«primitiveQueryCall(typeof(Boolean), queryCall)»'''
    }

    def dispatch String expressionText(StringQueryCall queryCall) {
        '''«primitiveQueryCall(typeof(String), queryCall)»'''
    }

    def dispatch String expressionText(EnumerationQueryCall queryCall) {
        '''«primitiveQueryCall(typeof(Integer), queryCall)»'''
    }

    def dispatch String expressionText(CustomTypedQueryCall queryCall) {
        '''«primitiveQueryCall(typeof(String), queryCall)»'''
    }

    def dispatch String expressionText(TimeQueryCall queryCall) {
        '''«primitiveQueryCall(typeof(LocalTime), queryCall)»'''
    }

    def dispatch String expressionText(DateQueryCall queryCall) {
        '''«primitiveQueryCall(typeof(LocalDate), queryCall)»'''
    }

    def dispatch String expressionText(TimestampQueryCall queryCall) {
        '''«primitiveQueryCall(typeof(OffsetDateTime), queryCall)»'''
    }

    def <T> String primitiveQueryCall(Class<T> clazz, PrimitiveQueryCall queryCall) {
        val queryCallParam = queryCall.input
        val inputType = '''super.getFqName("«queryCallParam.typeName.namespace»", "«queryCallParam.typeName.name»")'''
        val uuid = newUuid()
        '''
            ((java.util.function.Supplier<«clazz.name»>) () -> {
                hu.blackbelt.judo.dao.api.Payload payload_«uuid» = «queryCallParam.value.asPayload()»;
                «IF queryCall.staticCall»
                    return super.primitiveQueryCall(«clazz.name».class, super.replaceSeparator("«queryCall.subject»"), "«queryCall.queryName»", «inputType», payload_«uuid»);
                «ELSE»
                    return super.primitiveQueryCall(«clazz.name».class, «queryCall.subject.expressionText», "«queryCall.queryName»", «inputType», payload_«uuid»);
                «ENDIF»
            }).get()
        '''
    }

    def dispatch String expressionText(ComplexQueryCall queryCall) {
        val queryCallParam = queryCall.input
        val inputType = '''super.getFqName("«queryCallParam.typeName.namespace»", "«queryCallParam.typeName.name»")'''
        val uuid = newUuid()
        '''
            ((java.util.function.Supplier<java.util.Collection<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>>) () -> {
                hu.blackbelt.judo.dao.api.Payload payload_«uuid» = «queryCallParam.value.asPayload()»;
                «IF queryCall.staticCall»
                    return super.complexQueryCall(super.getFqName("«queryCall.typeName.namespace»", "«queryCall.typeName.name»"), super.replaceSeparator("«queryCall.subject»"), "«queryCall.queryName»", «inputType», payload_«uuid»);
                «ELSE»
                    return super.complexQueryCall(«queryCall.subject.expressionText», super.getFqName("«queryCall.typeName.namespace»", "«queryCall.typeName.name»"), "«queryCall.queryName»", «inputType», payload_«uuid»);
                «ENDIF»
            }).get()
        '''
    }

    def dispatch String expressionText(ObjectSelectorExpression exp) {
        switch (exp.operator) {
            case ANY: return '''functionRunner.any(«exp.collectionExpression.expressionText»)'''
            default: return exp.collectionExpression.expressionText
        }
    }

    def dispatch String expressionText(ScriptObjectSelectorExpression exp) {
        var orderByList = orderByList(exp.orderBy, exp.collectionExpression.iteratorVariableName)
        switch (exp.selector) {
            case HEAD: {
                if (!orderByList.empty) {
                    return '''functionRunner.head(«exp.collectionExpression.expressionText», «orderByList»)'''
                } else {
                    return '''functionRunner.head(«exp.collectionExpression.expressionText»)'''
                }
            }
            case TAIL: {
                if (!orderByList.empty) {
                    return '''functionRunner.tail(«exp.collectionExpression.expressionText», «orderByList»)'''
                } else {
                    return '''functionRunner.tail(«exp.collectionExpression.expressionText»)'''
                }
            }
            case ANY: {
                return '''functionRunner.any(«exp.collectionExpression.expressionText»)'''
            }
        }
    }

    def dispatch String expressionText(ScriptObjectsSelectorExpression exp) {
        var orderByList = orderByList(exp.orderBy, exp.collectionExpression.iteratorVariableName)
        switch (exp.selector) {
            case HEAD: {
                if (!orderByList.empty) {
                    return '''(java.util.Collection<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>)functionRunner.heads(«exp.collectionExpression.expressionText», «orderByList»)'''
                } else {
                    return '''(java.util.Collection<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>)functionRunner.heads(«exp.collectionExpression.expressionText»)'''
                }
            }
            case TAIL: {
                if (!orderByList.empty) {
                    return '''(java.util.Collection<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>)functionRunner.tails(«exp.collectionExpression.expressionText», «orderByList»)'''
                } else {
                    return '''(java.util.Collection<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>)functionRunner.tails(«exp.collectionExpression.expressionText»)'''
                }
            }
            case ANY: {
                return '''functionRunner.any(«exp.collectionExpression.expressionText»)'''
            }
        }
    }

    def String orderByList(List<OrderByItem> orderBys, String variableName) {
        var orderByList = newArrayList
        for (orderByItem : orderBys) {
            orderByList +=
                '''new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.SortOrderBy((java.util.function.Function<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>, java.lang.Object>)var_«variableName» -> «orderByItem.expression.expressionText», «orderByItem.descending»)''';
        }
        return orderByList.join(',')
    }

    def dispatch String expressionText(SortExpression exp) {
        var orderByList = orderByList(exp.orderBy, exp.collectionExpression.iteratorVariableName)
        if (!orderByList.empty) {
            '''functionRunner.sort(«exp.collectionExpression.expressionText», «orderByList»)'''
        } else {
            '''functionRunner.sort(«exp.collectionExpression.expressionText»)'''
        }

    }

    def dispatch String expressionText(CollectionFilterExpression exp) {
        val collectionText = exp.collectionExpression.expressionText
        '''functionRunner.filter(«collectionText», var_«exp.collectionExpression.iteratorVariableName» -> «exp.condition.expressionText»)'''
    }

    def dispatch String expressionText(CollectionNavigationFromCollectionExpression exp) {
        val baseAssignable = expressionText(exp.collectionExpression);
        return '''super.containersFromNavigation(«baseAssignable», "«exp.referenceName»")'''
    }

    def dispatch String expressionText(CollectionNavigationFromObjectExpression exp) {
        '''
            super.containersFromNavigation(«exp.objectExpression.expressionText», "«exp.referenceName»")
        '''
    }

    def dispatch String expressionText(ObjectNavigationExpression exp) {
        exp.lookupObjectExpression.asContainerSupplier
    }

    def dispatch String expressionText(SpawnCollectionExpression exp) {
        var originalContainerText = exp.collectionExpression.expressionText
        return '''super.spawnContainers(«exp.typeName.toEClass», «originalContainerText»)'''
    }

    def dispatch String expressionText(SpawnExpression exp) {
        var originalContainerText = exp.objectExpression.lookupObjectExpression.asContainerSupplier
        return '''super.spawnContainer(«exp.typeName.toEClass», «originalContainerText»)'''
    }

    def dispatch String expressionText(PrincipalExpression exp) {
        '''functionRunner.getPrincipal(«exp.typeName.toEClass»)''';
    }

    def String toEClass(TypeName typeName) {
        '''asmUtils.getClassByFQName(super.getFqName("«typeName.namespace»", "«typeName.name»")).get()''';
    }

    def dispatch String expressionText(TypeReference exp) {
        exp.lookupObjectExpression.asContainerSupplier
    }

    def dispatch String expressionText(ImmutableAwareObjectExpression exp) {
        if (exp.isImmutable) {
            '''createImmutableContainer(«exp.expression.expressionText»)'''
        } else {
            '''createMutableContainer(«exp.expression.expressionText»)'''
        }
    }

    def dispatch String expressionText(ImmutableAwareCollectionExpression exp) {
        if (exp.isImmutable) {
            '''createImmutableContainerList(«exp.expression.expressionText»)'''
        } else {
            '''createMutableContainerList(«exp.expression.expressionText»)'''
        }
    }

    def dispatch String expressionText(ScriptExpressionReference reference) {
        reference.expression.expressionText
    }

    def dispatch String expressionText(VariableReference variableReference) {
        generationError(variableReference)
    }

    def dispatch String expressionText(ObjectVariableReference expression) {
        '''var_«expression.variableName».value'''
    }

    def dispatch String expressionText(CollectionVariableReference expression) {
        '''var_«expression.variableName».value'''
    }

    def dispatch String asPayload(Expression expression) {
        expression.expressionText
    }

    def dispatch String asPayload(CollectionVariableReference reference) {
        '''
            new java.util.ArrayList(var_«reference.variable.name».value.stream()
                   .map(container -> container.getPayload())
                   .filter(p -> !p.isEmpty())
                   .collect(java.util.stream.Collectors.toCollection(java.util.LinkedHashSet::new)))
        '''
    }

    def dispatch String asPayload(ObjectSelectorExpression exp) {
        '''((java.util.function.Function<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container, hu.blackbelt.judo.dao.api.Payload>) (c) -> c == null ? null : c.getPayload()).apply(«exp.expressionText»)'''
    }

    def dispatch String asPayload(ScriptExpressionReference scriptExpression) {
        scriptExpression.expression.asPayload()
    }

    def dispatch String asPayload(ObjectExpression objectNavigation) {
        val uuid = newUuid
        '''
            ((java.util.function.Supplier<hu.blackbelt.judo.dao.api.Payload>) () -> {
                hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container c_«uuid» = «lookupObjectExpression(objectNavigation).asContainerSupplier»;
                return c_«uuid» != null
                        ? c_«uuid».getPayload()
                        : null;
            }).get()

        '''
    }

    def dispatch String asPayload(PrimitiveQueryCall queryCall) {
        queryCall.expressionText
    }

    def dispatch String asPayload(CollectionExpression collectionNavigation) {
        '''new java.util.ArrayList(«collectionNavigation.expressionText».stream().map(container -> container.getPayload()).collect(java.util.stream.Collectors.toCollection(java.util.LinkedHashSet::new)))'''
    }

    def dispatch String asPayload(ImmutableCollection collection) {
        '''new java.util.ArrayList(«collection.expressionText».stream().map(container -> container.getPayload()).collect(java.util.stream.Collectors.toCollection(java.util.LinkedHashSet::new)))'''
    }

    def dispatch String asPayload(ScriptOperationCall operationCall) {
        if (operationCall instanceof BoundCollectionOperationCall || operationCall instanceof UnboundCollectionOperationCall) {
            '''new java.util.ArrayList(«operationCall.expressionText».stream().map(container -> container.getPayload()).collect(java.util.stream.Collectors.toCollection(java.util.LinkedHashSet::new)))'''
        } else {
            '''«operationCall.expressionText».getPayload()'''
        }
    }

    def dispatch String expressionText(TimestampExpression expression) {
        switch (expression) {
            TimestampAdditionExpression: {
                var durationInBaseUnits = expression.duration.expressionText // e.g. 1 minute
                // in case of minutes, dividend is 60
                var durationInSeconds = '''«durationInBaseUnits».multiply(new java.math.BigDecimal("«expression.secondDividend.toString»")).divide(new java.math.BigDecimal("«expression.secondDivisor.toString»")«divisionParameters»)'''
                var offsetDateTime = expression.timestamp.expressionText
                switch (expression.operator) {
                    case ADD: '''(«offsetDateTime»).plus(«durationInSeconds».longValue(), java.time.temporal.ChronoUnit.SECONDS)'''
                    case SUBSTRACT: '''(«offsetDateTime»).minus(«durationInSeconds».longValue(), java.time.temporal.ChronoUnit.SECONDS)'''
                }
            }
            TimestampAggregatedExpression : {
                val collectionText = expression.collectionExpression.expressionText
                var functionName = expression.operator.getName.toLowerCase
                if (functionName.equals("avg")) {
                    functionName = "avgTimestamp"
                }
                '''functionRunner.«functionName»(«collectionText», var_«expression.variableName» -> «expression.expression.expressionText»)'''
            }

            TimestampAttribute: {
                '''(left)'''.
                    wrapUndefined('''«objectAttributePayload(expression.objectExpression, expression.attributeName)».get("«expression.attributeName»")''',
                        "java.time.OffsetDateTime", "java.time.OffsetDateTime")
            }
            TimestampConstant: '''java.time.OffsetDateTime.parse("«expression.value.format(DateTimeFormatter.ISO_OFFSET_DATE_TIME)»")'''
            TimestampSwitchExpression: {
                '''(
                «FOR switchCase : expression.cases SEPARATOR ':'»
                    («switchCase.condition.expressionText») ?
                        («switchCase.expression.expressionText»)
                «ENDFOR»
                : («expression.defaultExpression.expressionText»)
                )
            '''
            }
            TimestampVariableReference: {
                "var_" + expression.variableName + ".value"
            }
            TimestampEnvironmentVariable:
                '''((java.time.OffsetDateTime)functionRunner.getVariable("«expression.typeName.namespace»", "«expression.typeName.name»","«expression.category»", «expression.variableName.expressionText»))'''

            default:
                generationError(expression)
        }
    }

    def dispatch String expressionText(TimeExpression expression) {
        switch (expression) {
            TimeAdditionExpression: {
                var durationInBaseUnits = expression.duration.expressionText // e.g. 1 minute
                // in case of minutes, dividend is 60
                var durationInSeconds = '''«durationInBaseUnits».multiply(new java.math.BigDecimal("«expression.secondDividend.toString»")).divide(new java.math.BigDecimal("«expression.secondDivisor.toString»")«divisionParameters»)'''
                var localTime = expression.time.expressionText
                switch (expression.operator) {
                    case ADD: '''(«localTime»).plus(«durationInSeconds».longValue(), java.time.temporal.ChronoUnit.SECONDS)'''
                    case SUBSTRACT: '''(«localTime»).minus(«durationInSeconds».longValue(), java.time.temporal.ChronoUnit.SECONDS)'''
                }
            }
            TimeAggregatedExpression : {
                val collectionText = expression.collectionExpression.expressionText
                var functionName = expression.operator.getName.toLowerCase
                if (functionName.equals("avg")) {
                    functionName = "avgTime"
                }
                '''functionRunner.«functionName»(«collectionText», var_«expression.variableName» -> «expression.expression.expressionText»)'''
            }

            TimeAttribute: {
                '''(left)'''.
                    wrapUndefined('''«objectAttributePayload(expression.objectExpression, expression.attributeName)».get("«expression.attributeName»")''',
                        "java.time.LocalTime", "java.time.LocalTime")
            }
            TimeConstant: '''java.time.LocalTime.parse("«expression.value.format(DateTimeFormatter.ISO_LOCAL_TIME)»")'''
            TimeSwitchExpression: {
                '''(
                «FOR switchCase : expression.cases SEPARATOR ':'»
                    («switchCase.condition.expressionText») ?
                        («switchCase.expression.expressionText»)
                «ENDFOR»
                : («expression.defaultExpression.expressionText»)
                )
            '''
            }
            TimeVariableReference: {
                "var_" + expression.variableName + ".value"
            }
            TimeEnvironmentVariable:
                '''((java.time.LocalTime)functionRunner.getVariable("«expression.typeName.namespace»", "«expression.typeName.name»", "«expression.category»", «expression.variableName.expressionText»))'''

            default:
                generationError(expression)
        }
    }

    def dispatch String expressionText(DateExpression expression) {
        switch (expression) {
            DateAdditionExpression: {
                var durationInBaseUnits = expression.duration.expressionText
                var durationInDays = '''«durationInBaseUnits».multiply(new java.math.BigDecimal("«expression.dayDividend.toString»")).divide(new java.math.BigDecimal("«expression.dayDivisor.toString»")«divisionParameters»)'''
                var localDate = expression.expression.expressionText
                switch (expression.operator) {
                    case ADD: '''(«localDate»).plus(«durationInDays».longValue(), java.time.temporal.ChronoUnit.DAYS)'''
                    case SUBSTRACT: '''(«localDate»).minus(«durationInDays».longValue(), java.time.temporal.ChronoUnit.DAYS)'''
                }
            }

            DateAggregatedExpression: {
                val collectionText = expression.collectionExpression.expressionText
                var functionName = expression.operator.getName.toLowerCase
                if (functionName.equals("avg")) {
                    functionName = "avgDate"
                }
                '''functionRunner.«functionName»(«collectionText», var_«expression.variableName» -> «expression.expression.expressionText»)'''
            }
            DateAttribute: {
                '''(left)'''.
                    wrapUndefined('''«objectAttributePayload(expression.objectExpression, expression.attributeName)».get("«expression.attributeName»")''',
                        "java.time.LocalDate", "java.time.LocalDate")
            }
            DateConstant: '''java.time.LocalDate.parse("«expression.value.toString»")'''
            DateVariableReference: {
                "var_" + expression.variableName + ".value"
            }
            DateSwitchExpression: {
                '''(
                «FOR switchCase : expression.cases SEPARATOR ':'»
                    («switchCase.condition.expressionText») ?
                        («switchCase.expression.expressionText»)
                «ENDFOR»
                : («expression.defaultExpression.expressionText»)
                )
            '''
            }
            DateEnvironmentVariable:
                '''((java.time.LocalDate)functionRunner.getVariable("«expression.typeName.namespace»", "«expression.typeName.name»","«expression.category»", «expression.variableName.expressionText»))'''


            default:
                generationError(expression)
        }
    }

    def String wrapUndefined(CharSequence operation, String left, String right, String type, String leftType,
        String rightType) {
        val uuid = newUuid()
        '''
            ((java.util.function.BiFunction<«leftType», «rightType», «type»>) (left_«uuid», right_«uuid») -> {
                return ((java.util.Objects.isNull(left_«uuid») || java.util.Objects.isNull(right_«uuid»)) ? null : («operation.toString().replaceAll("left", "left_"+uuid).replaceAll("right", "right_"+uuid)»));
            }).apply((«leftType»)«left», («rightType»)«right»)
        '''
    }

    def String wrapUndefined(CharSequence operation, String left, String type, String leftType) {
        val uuid = newUuid()
        '''
            ((java.util.function.Function<«leftType», «type»>) (left_«uuid») -> {
                return ((java.util.Objects.isNull(left_«uuid») ? null : («operation.toString().replaceAll("left", "left_"+uuid)»)));
            }).apply((«leftType»)«left»)
        '''
    }

    def dispatch String expressionText(LogicalExpression exp) {
        switch (exp) {
            BooleanConstant: '''java.lang.Boolean.valueOf(«exp.isValue»)'''
            BooleanEnvironmentVariable:
                '''((java.lang.Boolean)functionRunner.getVariable("«exp.typeName.namespace»", "«exp.typeName.name»","«exp.category»", «exp.variableName.expressionText»))'''

            BooleanVariableReference: {
                "var_" + exp.variableName + ".value"
            }
            ContainsExpression: {
                '''functionRunner.contains(«exp.collectionExpression.expressionText», «exp.objectExpression.expressionText»)'''
            }
            DateComparison: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case EQUAL:
                        '''left.compareTo(right) == 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.time.LocalDate", "java.time.LocalDate")
                    case GREATER_OR_EQUAL:
                        '''left.compareTo(right) >= 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.time.LocalDate", "java.time.LocalDate")
                    case GREATER_THAN:
                        '''left.compareTo(right) > 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.time.LocalDate", "java.time.LocalDate")
                    case LESS_OR_EQUAL:
                        '''left.compareTo(right) <= 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.time.LocalDate", "java.time.LocalDate")
                    case LESS_THAN:
                        '''left.compareTo(right) < 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.time.LocalDate", "java.time.LocalDate")
                    case NOT_EQUAL:
                        '''left.compareTo(right) != 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.time.LocalDate", "java.time.LocalDate")
                }
            }
            DecimalComparison: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case EQUAL:
                        '''left.compareTo(new java.math.BigDecimal(java.lang.String.valueOf(right))) == 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.Comparable", "java.lang.Object")
                    case GREATER_OR_EQUAL:
                        '''left.compareTo(new java.math.BigDecimal(java.lang.String.valueOf(right))) >= 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.Comparable", "java.lang.Object")
                    case GREATER_THAN:
                        '''left.compareTo(new java.math.BigDecimal(java.lang.String.valueOf(right))) > 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.Comparable", "java.lang.Object")
                    case LESS_OR_EQUAL:
                        '''left.compareTo(new java.math.BigDecimal(java.lang.String.valueOf(right))) <= 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.Comparable", "java.lang.Object")
                    case LESS_THAN:
                        '''left.compareTo(new java.math.BigDecimal(java.lang.String.valueOf(right))) < 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.Comparable", "java.lang.Object")
                    case NOT_EQUAL:
                        '''left.compareTo(new java.math.BigDecimal(java.lang.String.valueOf(right))) != 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.Comparable", "java.lang.Object")
                }
            }
            Empty: {
                '''functionRunner.empty(«exp.collectionExpression.expressionText»)'''
            }
            EnumerationComparison: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case EQUAL: '''«left».equals(«right»)'''
                    case NOT_EQUAL: '''!«left».equals(«right»)'''
                }
            }
            Exists: {
                val collectionText = exp.collectionExpression.expressionText
                '''functionRunner.exists(«collectionText», var_«exp.collectionExpression.iteratorVariableName» -> «exp.condition.expressionText»)'''
            }
            ForAll: {
                val collectionText = exp.collectionExpression.expressionText
                '''functionRunner.exists(«collectionText», var_«exp.collectionExpression.iteratorVariableName» -> «exp.condition.expressionText»)'''
            }
            IntegerComparison: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case EQUAL:
                        '''left.compareTo(right) == 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.math.BigInteger",
                            "java.math.BigInteger")
                    case GREATER_OR_EQUAL:
                        '''left.compareTo(right) >= 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.math.BigInteger", "java.math.BigInteger")
                    case GREATER_THAN:
                        '''left.compareTo(right) > 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.math.BigInteger", "java.math.BigInteger")
                    case LESS_OR_EQUAL:
                        '''left.compareTo(right) <= 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.math.BigInteger", "java.math.BigInteger")
                    case LESS_THAN:
                        '''left.compareTo(right) < 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.math.BigInteger",
                            "java.math.BigInteger")
                    case NOT_EQUAL:
                        '''left.compareTo(right) != 0'''.wrapUndefined(left, right, "java.lang.Boolean", "java.math.BigInteger",
                            "java.math.BigInteger")
                }
            }
            IsAssignableExpression: {
                var containerText = exp.objectExpression.lookupObjectExpression.asContainerSupplier
                '''functionRunner.isAssignable(«containerText», «exp.elementName.toEClass»)'''
            }
            IsCurrentActorExpression: {
                '''functionRunner.isCurrentActor(«exp.typeName.toEClass»)'''
            }
            KleeneExpression: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case AND:
                        '''hu.blackbelt.judo.operation.utils.Kleene.and(«left», «right»)'''
                    case OR:
                        '''hu.blackbelt.judo.operation.utils.Kleene.or(«left», «right»)'''
                    case IMPLIES:
                        '''hu.blackbelt.judo.operation.utils.Kleene.implies(«left», «right»)'''
                    case XOR:
                        '''hu.blackbelt.judo.operation.utils.Kleene.xor(«left», «right»)'''
                }
            }
            Like: {
                '''functionRunner.like(«exp.expression.expressionText», «exp.pattern.expressionText», «exp.caseInsensitive»)'''
            }
            LogicalAttribute: {
                '''(left)'''.
                    wrapUndefined('''«objectAttributePayload(exp.objectExpression, exp.attributeName)».get("«exp.attributeName»")''',
                        "java.lang.Boolean", "java.lang.Boolean")
            }
            Matches: {
                '''functionRunner.matches(«exp.expression.expressionText», «exp.pattern.expressionText»)'''
            }
            MemberOfExpression: {
                '''functionRunner.contains(«exp.collectionExpression.expressionText», «exp.objectExpression.expressionText»)'''
            }
            NegationExpression: {
                '''(hu.blackbelt.judo.operation.utils.Kleene.not(«exp.expression.expressionText»))'''
            }
            ObjectComparison: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case EQUAL: '''java.util.Objects.equals(«left», «right»)'''
                    case NOT_EQUAL: '''!java.util.Objects.equals(«left», «right»)'''
                }
            }
            StringComparison: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case EQUAL:
                        '''(left.equals(right))'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.String", "java.lang.Object")
                    case NOT_EQUAL:
                        '''(!left.equals(right))'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.String", "java.lang.Object")
                    case GREATER_OR_EQUAL:
                        '''(left.compareTo(right) >= 0)'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.String", "java.lang.Object")
                    case GREATER_THAN:
                        '''(left».compareTo(right) > 0)'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.String", "java.lang.Object")
                    case LESS_OR_EQUAL:
                        '''(left».compareTo(right) <= 0)'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.String", "java.lang.Object")
                    case LESS_THAN:
                        '''(left.compareTo(right) < 0)'''.wrapUndefined(left, right, "java.lang.Boolean", "java.lang.String", "java.lang.Object")
                }
            }
            TimestampComparison: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case EQUAL:
                        '''left.compareTo(right) == 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.OffsetDateTime", "java.time.OffsetDateTime")
                    case GREATER_OR_EQUAL:
                        '''left.compareTo(right) >= 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.OffsetDateTime", "java.time.OffsetDateTime")
                    case GREATER_THAN:
                        '''left.compareTo(right) > 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.OffsetDateTime", "java.time.OffsetDateTime")
                    case LESS_OR_EQUAL:
                        '''left.compareTo(right) <= 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.OffsetDateTime", "java.time.OffsetDateTime")
                    case LESS_THAN:
                        '''left.compareTo(right) < 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.OffsetDateTime", "java.time.OffsetDateTime")
                    case NOT_EQUAL:
                        '''left.compareTo(right) != 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.OffsetDateTime", "java.time.OffsetDateTime")
                }
            }
            TimeComparison: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case EQUAL:
                        '''left.compareTo(right) == 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.LocalTime", "java.time.LocalTime")
                    case GREATER_OR_EQUAL:
                        '''left.compareTo(right) >= 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.LocalTime", "java.time.LocalTime")
                    case GREATER_THAN:
                        '''left.compareTo(right) > 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.LocalTime", "java.time.LocalTime")
                    case LESS_OR_EQUAL:
                        '''left.compareTo(right) <= 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.LocalTime", "java.time.LocalTime")
                    case LESS_THAN:
                        '''left.compareTo(right) < 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.LocalTime", "java.time.LocalTime")
                    case NOT_EQUAL:
                        '''left.compareTo(right) != 0'''.wrapUndefined(left, right, "java.lang.Boolean",
                            "java.time.LocalTime", "java.time.LocalTime")
                }
            }

            UndefinedComparison: {
                if (exp.expression instanceof AttributeSelector) {
                    val attributeSelector = exp.expression as AttributeSelector;
                    '''java.util.Objects.isNull(«attributeSelector.objectExpression.expressionText».containerPayloadGet("«attributeSelector.attributeName»"))'''
                } else if (exp.expression instanceof EnvironmentVariable) {
                    val environmentVariable = exp.expression as EnvironmentVariable;
                    '''java.util.Objects.isNull(functionRunner.getVariable("«environmentVariable.typeName.namespace»", "«environmentVariable.typeName.name»","«environmentVariable.category»", «environmentVariable.variableName.expressionText»))'''
                } else if (exp.expression instanceof ObjectExpression) {
                    val objectNavigationExpression = exp.expression as ObjectExpression;
                    val lookup = objectNavigationExpression.lookupObjectExpression;
                    '''
                        ((java.util.function.Supplier<java.lang.Boolean>) () -> {
                            «lookup.lookup»
                            return java.util.Objects.isNull(«lookup.name»);
                        }).get()
                    '''
                } else {
                    throw new IllegalArgumentException("Undefined comparison is not supported on: " + exp.expression.class.simpleName);
                }
            }
            default:
                generationError(exp)
        }
    }

    def dispatch String expressionText(NumericExpression expression) {
        switch (expression) {
            DateDifferenceExpression: {
                var from = expression.startDate.expressionText
                var to = expression.endDate.expressionText
                '''java.math.BigDecimal.valueOf(«from».until(«to», java.time.temporal.ChronoUnit.DAYS)).multiply(new java.math.BigDecimal("«expression.dayDivisor.toString»")).divide(new java.math.BigDecimal("«expression.dayDividend.toString»")«divisionParameters»)'''
            }
            DecimalAggregatedExpression: {
                val collectionText = expression.collectionExpression.expressionText
                var functionName = expression.operator.getName.toLowerCase
                if (functionName.equals("sum")) {
                    functionName = "sumDecimal"
                }
                '''functionRunner.«functionName»(«collectionText», var_«expression.variableName» -> new java.math.BigDecimal(java.lang.String.valueOf(«expression.expression.expressionText»)))'''
            }
            DecimalEnvironmentVariable: '''((java.math.BigDecimal)functionRunner.getVariable("«expression.typeName.namespace»", "«expression.typeName.name»","«expression.category»", «expression.variableName.expressionText»))'''
            DecimalArithmeticExpression: {
                var operandText = switch (expression.operator) {
                    case ADD: 'add'
                    case SUBSTRACT: 'subtract'
                    case MULTIPLY: 'multiply'
                    case DIVIDE: 'divide'
                    default: throw new IllegalArgumentException(expression.operator + " is not supported on " + DecimalArithmeticExpression.simpleName)
                }
                '''new java.math.BigDecimal(java.lang.String.valueOf(left)).«operandText»(new java.math.BigDecimal(java.lang.String.valueOf(right))«IF 'divide'.equals(operandText)»«divisionParameters»«ENDIF»)'''.
                    wrapUndefined(expression.left.expressionText, expression.right.expressionText, "java.math.BigDecimal", "java.lang.Object", "java.lang.Object")
            }
            DecimalAttribute: {
                "(new java.math.BigDecimal(left.toString()))".wrapMeasured(expression.rateDividend,
                    expression.rateDivisor, true).
                    wrapUndefined('''«objectAttributePayload(expression.objectExpression, expression.attributeName)».get("«expression.attributeName»")''',
                        "java.math.BigDecimal", "java.lang.Object")
            }
            MeasuredDecimal: {
                '''java.math.BigDecimal.valueOf(«expression.value.toString»)'''.toString.wrapMeasured(
                    expression.rateDividend, expression.rateDivisor, true)
            }
            MeasuredDecimalEnvironmentVariable: {
                '''((java.math.BigDecimal)functionRunner.getVariable("«expression.typeName.namespace»", "«expression.typeName.name»","«expression.category»", «expression.variableName.expressionText»))'''
            }
            DecimalConstant: '''(new java.math.BigDecimal("«expression.value.toString»"))'''
            DecimalOppositeExpression:
                '''left.negate()'''.wrapUndefined(expression.expression.expressionText, "java.math.BigDecimal",
                    "java.math.BigDecimal")
            DecimalSwitchExpression: '''(
                «FOR switchCase : expression.cases SEPARATOR ':'»
                    («switchCase.condition.expressionText») ?
                        («switchCase.expression.expressionText»)
                «ENDFOR»
                : («expression.defaultExpression.expressionText»)
                )
            '''
            DecimalVariableReference: '''var_«expression.variableName».value'''
            TimestampDifferenceExpression: {
                var from = expression.startTimestamp.expressionText
                var to = expression.endTimestamp.expressionText
                '''java.math.BigDecimal.valueOf(«from».until(«to», java.time.temporal.ChronoUnit.MILLIS)).multiply(new java.math.BigDecimal("«expression.secondDivisor.toString»")).divide(java.math.BigDecimal.valueOf(1000)).divide(new java.math.BigDecimal("«expression.secondDividend.toString»")«divisionParameters»)'''
            }
            TimeDifferenceExpression: {
                var from = expression.startTime.expressionText
                var to = expression.endTime.expressionText
                '''java.math.BigDecimal.valueOf(«from».until(«to», java.time.temporal.ChronoUnit.MILLIS)).multiply(new java.math.BigDecimal("«expression.secondDivisor.toString»")).divide(java.math.BigDecimal.valueOf(1000)).divide(new java.math.BigDecimal("«expression.secondDividend.toString»")«divisionParameters»)'''
            }
            default:
                generationError(expression)
        }
    }

    def String wrapMeasured(String textToWrap, BigDecimal dividend, BigDecimal divisor,
        boolean toBase) {
        var textValue = textToWrap
        if (dividend !== null && !dividend.equals(divisor)) {
            if (toBase) {
                textValue = textToWrap +
                    '''.multiply(new java.math.BigDecimal(java.lang.String.valueOf(«dividend»))).divide(new java.math.BigDecimal(java.lang.String.valueOf(«divisor»))«divisionParameters»)'''
            } else {
                textValue = textToWrap +
                    '''.multiply(new java.math.BigDecimal(java.lang.String.valueOf(«divisor»))).divide(new java.math.BigDecimal(java.lang.String.valueOf(«dividend»))«divisionParameters»)'''
            }
        }
        return textValue;
    }

    def String objectAttributePayload(ObjectExpression expression, String attributeName) {
        if (expression instanceof TypeReference) {
            var typeRef = expression as TypeReference
            '''super.getStaticData("«typeRef.typeName.namespace»", "«typeRef.typeName.name»", "«attributeName»")'''
        } else {
            '''(«expression.expressionText» == null ? hu.blackbelt.judo.dao.api.Payload.empty() : «expression.expressionText».getPayload())'''
        }
    }

    def dispatch String expressionText(IntegerExpression expression) {
        switch (expression) {
            CountExpression: {
                '''functionRunner.count(«expression.collectionExpression.expressionText»)'''
            }
            IntegerAggregatedExpression: {
                val collectionText = expression.collectionExpression.expressionText
                var functionName = expression.operator.getName.toLowerCase
                if (functionName.equals("sum")) {
                    functionName = "sumInteger"
                }
                '''functionRunner.«functionName»(«collectionText», var_«expression.variableName» -> «expression.expression.expressionText»)'''
            }
            IntegerArithmeticExpression: {
                var operandText = switch (expression.operator) {
                    case ADD: 'add'
                    case SUBSTRACT: 'subtract'
                    case MODULO: 'mod'
                    case MULTIPLY: 'multiply'
                    case DIVIDE: 'divide'
                }
                '''left.«operandText»(right)'''.wrapUndefined(expression.left.expressionText,
                    expression.right.expressionText, "java.math.BigInteger", "java.math.BigInteger",
                    "java.math.BigInteger")
            }
            IntegerAttribute: {
                '''(new java.math.BigInteger(left.toString()))'''.
                    wrapUndefined('''«objectAttributePayload(expression.objectExpression, expression.attributeName)».get("«expression.attributeName»")''',
                        "java.math.BigInteger", "java.lang.Object")
            }
            IntegerConstant: '''(new java.math.BigInteger("«expression.value.toString»"))'''
            IntegerOppositeExpression:
                '''left.negate()'''.wrapUndefined(expression.expression.expressionText, "java.math.BigInteger",
                    "java.math.BigInteger")
            IntegerVariableReference:
                "var_" + expression.variable.name + ".value"
            IntegerSwitchExpression: '''(
                «FOR switchCase : expression.cases SEPARATOR ':'»
                    («switchCase.condition.expressionText») ?
                        («switchCase.expression.expressionText»)
                «ENDFOR»
                : («expression.defaultExpression.expressionText»)
                )
            '''
            Length:
                '''java.math.BigInteger.valueOf(left.length())'''.wrapUndefined(expression.expression.expressionText,
                    "java.math.BigInteger", "java.lang.String")
            IntegerRoundExpression:
                '''(left).setScale(0, java.math.RoundingMode.HALF_UP).toBigInteger()'''.wrapUndefined(
                    expression.expression.expressionText, "java.math.BigInteger", "java.math.BigDecimal")
            IntegerEnvironmentVariable: '''((java.math.BigInteger)functionRunner.getVariable("«expression.typeName.namespace»", "«expression.typeName.name»","«expression.category»", «expression.variableName.expressionText»))'''
            default:
                generationError(expression)
        }
    }

    def dispatch String expressionText(StringExpression expression) {
        switch (expression) {
            Concatenate:
                '''(left + right)'''.wrapUndefined(expression.left.expressionText, expression.right.expressionText,
                    "java.lang.String", "java.lang.String", "java.lang.String")
            LowerCase:
                '''left.toLowerCase()'''.wrapUndefined(expression.expression.expressionText, "java.lang.String", "java.lang.String")
            Replace:
                '''functionRunner.replace(left, «expression.pattern.expressionText», «expression.replacement.expressionText»)'''.
                    wrapUndefined(expression.expression.expressionText, "java.lang.String", "java.lang.String")
            StringAggregatedExpression: {
                val collectionText = expression.collectionExpression.expressionText
                val functionName = expression.operator.getName.toLowerCase
                '''functionRunner.«functionName»(«collectionText», var_«expression.variableName» -> «expression.expression.expressionText»)'''
            }
            StringAttribute: '''((java.lang.String)«objectAttributePayload(expression.objectExpression, expression.attributeName)».get("«expression.attributeName»"))'''
            StringConstant: '''"«expression.value
                                           .replaceAll("\\\\", "\\\\\\\\")
                                           .replaceAll("\"", "\\\\\"")
                                           .replaceAll("\n", "\\\\n")
                                           .replaceAll("\b", "\\\\b")
                                           .replaceAll("\t", "\\\\t")
                                           .replaceAll("\f", "\\\\f")
                                           .replaceAll("\r", "\\\\r")»"'''
            StringSwitchExpression: '''(
                «FOR switchCase : expression.cases SEPARATOR ':'»
                    («switchCase.condition.expressionText») ?
                        «switchCase.expression.expressionText»
                «ENDFOR»
                : («expression.defaultExpression.expressionText»)
                )
            '''
            StringVariableReference: '''var_«expression.variable.name».value'''
            SubString:
                '''functionRunner.substring(left, «expression.position.expressionText», «expression.length.expressionText»)'''.
                    wrapUndefined(expression.expression.expressionText, "java.lang.String", "java.lang.String")
            Trim:
                "left.trim()".wrapUndefined(expression.expression.expressionText, "java.lang.String", "java.lang.String")
            UpperCase:
                '''left.toUpperCase()'''.wrapUndefined(expression.expression.expressionText, "java.lang.String", "java.lang.String")
            StringEnvironmentVariable: '''((java.lang.String)functionRunner.getVariable("«expression.typeName.namespace»", "«expression.typeName.name»","«expression.category»", «expression.variableName.expressionText»))'''
            AsString: '''
                «IF expression.expression instanceof EnumerationExpression»
                    asmUtils.resolve("«expression.enumType.namespace».«expression.enumType.name»".replaceAll("::", "."))
                            .filter(c -> c instanceof org.eclipse.emf.ecore.EEnum)
                            .map(c -> ((org.eclipse.emf.ecore.EEnum) c).getEEnumLiteral(coerce(«expression.expression.expressionText», java.lang.Integer.class)))
                            .map(l -> l.getLiteral())
                            .orElse(null)
                «ELSE»
                    coerce(«expression.expression.expressionText», java.lang.String.class)
                «ENDIF»
            '''
            default:
                generationError(expression)
        }
    }

    def dispatch String expressionText(EnumerationExpression expression) {
        switch (expression) {
            EnumerationAttribute: '''((java.lang.Integer)«objectAttributePayload(expression.objectExpression, expression.attributeName)».get("«expression.attributeName»"))'''
            EnumerationVariableReference: '''var_«expression.variable.name».value'''
            Literal: {
                val stringValue = expression.value
                val enumTypeName = expression.enumeration
                '''getEnumOrdinal("«enumTypeName.namespace»","«enumTypeName.name»", "«stringValue»")'''
            }
            EnumerationSwitchExpression: {
                '''
                    («FOR switchCase : expression.cases SEPARATOR ':'»
                            («switchCase.condition.expressionText») ?
                                («switchCase.expression.expressionText»)
                    «ENDFOR»
                    : («expression.defaultExpression.expressionText»)
                    )
                '''
            }
            LiteralEnvironmentVariable: '''((java.lang.Integer)functionRunner.getVariable("«expression.typeName.namespace»", "«expression.typeName.name»","«expression.category»", «expression.variableName.expressionText»))'''
            default:
                expression.generationError
        }
    }

    def dispatch String expressionText(CustomExpression expression) {
        switch (expression) {
            CustomVariableReference: '''var_«expression.variableName».value'''
            default: expression.generationError
        }
    }

    def String generationError(Object object) {
        throw new UnsupportedOperationException("Cannot generate text from : " + object + " " + object.class)
    }

    def dispatch String generateStatement(ScriptStatement statement) {
        generationError(statement);
    }

    def dispatch String generateStatement(CallStatement statement) {
        val operationCall = statement.call
        '''«operationCall.expressionText»;'''
    }

    def dispatch String generateStatement(ScriptIfStatement statement) {
        val singleThen = !(statement.ifBranch instanceof ScriptBlock)
        val singleElse = !(statement.elseBranch instanceof ScriptBlock)
        '''
            if (java.lang.Boolean.TRUE.equals(«statement.condition.expressionText»))
            «IF singleThen»{«ENDIF»
                «statement.ifBranch.generateStatement»
            «IF singleThen»}«ENDIF»
            «IF statement.elseBranch !== null»
                else
                «IF singleElse»{«ENDIF»
                «statement.elseBranch.generateStatement»
                «IF singleElse»}«ENDIF»
            «ENDIF»
        '''
    }

    def dispatch String generateStatement(ScriptWhileStatement statement) {
        val singleStatement = !(statement.statement instanceof ScriptBlock)
        '''
            while («statement.condition.expressionText»)
            «IF singleStatement»{«ENDIF»
            «statement.statement.generateLog»
            «statement.statement.generateStatement»
            «IF singleStatement»}«ENDIF»
        '''
    }

    def dispatch String generateStatement(ScriptForStatement statement) {
        val action = statement.statement;
        '''
            for (hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container var_«statement.variable.name»_value : «statement.reference.expressionText») {
                hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container> var_«statement.variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();
                var_«statement.variable.name».value = var_«statement.variable.name»_value;

                «IF action instanceof ScriptBlock»
                    «FOR actionStatement : action.statements»
                        «actionStatement.generateLog»
                        «actionStatement.generateStatement»
                    «ENDFOR»
                «ELSE»
                    «action.generateLog»
                    «action.generateStatement»
                «ENDIF»
            }
        '''
    }

    static class ContainerLookup {

        val String lookup
        val String name

        new(String lookup, String name) {
            this.lookup = lookup
            this.name = name
        }

        def String asContainerSupplier() {
            '''
                ((java.util.function.Supplier<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>) () -> {
                    «lookup»
                    return «name»;
                }).get()
            '''
        }

    }

    static class ReferenceLookup {
        val ContainerLookup container
        val String ref

        new(ContainerLookup container, String ref) {
            this.container = container
            this.ref = ref
        }
    }

    def ReferenceLookup addRemoveReferenceText(ScriptExpressionReference ref) {
        var ContainerLookup base;
        var String referenceName
        val exp = ref.expression;
        var ReferenceLookup result;
        switch (exp) {
            AttributeSelector: {
                referenceName = exp.attributeName
                base = lookupObjectExpression(exp.objectExpression)
                result = new ReferenceLookup(
                    base, '''«base.name».clazz.getEAllAttributes().stream().filter(r -> java.util.Objects.equals(r.getName(), "«referenceName»")).findAny().get()''');
            }
            CollectionNavigationFromObjectExpression: {
                referenceName = exp.referenceName
                base = lookupObjectExpression(exp.objectExpression)
                result = new ReferenceLookup(
                    base, '''«base.name».clazz.getEAllReferences().stream().filter(r -> java.util.Objects.equals(r.getName(), "«referenceName»")).findAny().get()''');
            }
            ObjectNavigationExpression: {
                referenceName = exp.referenceName
                base = lookupObjectExpression(exp.objectExpression)
                result = new ReferenceLookup(
                    base, '''«base.name».clazz.getEAllReferences().stream().filter(r -> java.util.Objects.equals(r.getName(), "«referenceName»")).findAny().get()''');

            }
            default:
                generationError(exp)
        }
        return result;
    }

    def ContainerLookup lookup(ObjectNavigationExpression exp) {
        var ContainerLookup s;
        var String result = "";
        if (exp.objectExpression instanceof ObjectNavigationExpression) {
            s = lookup(exp.objectExpression as ObjectNavigationExpression)
            result += s.lookup;
        } else if (exp.objectExpression instanceof TypeReference) {
            var typeRef = exp.objectExpression as TypeReference
            var staticContainerName = "container_" + newUuid()
            s = new ContainerLookup('''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container «staticContainerName» = super.getStaticDataContainer("«typeRef.typeName.namespace»", "«typeRef.typeName.name»");''',
                staticContainerName);
        } else {
            var String containerName;
            if (exp.objectExpression instanceof ObjectVariable) {
                containerName = (exp.objectExpression as ObjectVariable).variableName
            } else if (exp.objectExpression instanceof ObjectVariableReference) {
                containerName = (exp.objectExpression as ObjectVariableReference).variableName
            } else {
                containerName = "container_" + newUuid()
            }
            s = new ContainerLookup("", "var_" + containerName + ".value");
        }
        val String randomUuid = newUuid();
        var String containerName = "container_" + randomUuid
        val String payloadName = "payload_" + randomUuid;
        val String refName = "ref_" + randomUuid;
        result = '''
            «s.lookup»
            hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container «containerName» = null;
            if («s.name» != null) {
                org.eclipse.emf.ecore.EReference «refName» = «s.name».clazz.getEAllReferences().stream().filter(r -> java.util.Objects.equals(r.getName(), "«exp.referenceName»")).findAny().get();
                if (!«s.name».immutable && isMapped(«s.name».clazz) && isMappedReference(«s.name».clazz, «refName».getName())) {
                    java.util.List<hu.blackbelt.judo.dao.api.Payload> «payloadName»s = dao.getNavigationResultAt(«s.name».getId(), ref_«randomUuid»);
                    if («payloadName»s.isEmpty()) {
                        «containerName» = null;
                    } else {
                        hu.blackbelt.judo.dao.api.Payload «payloadName» = «payloadName»s.get(0);
                        «containerName» = createContainer(«refName».getEReferenceType(), «payloadName»);
                    }
                } else {
                    hu.blackbelt.judo.dao.api.Payload «payloadName» = (hu.blackbelt.judo.dao.api.Payload)«s.name».containerPayloadGet("«exp.referenceName»");
                    «containerName» = createContainer(«refName».getEReferenceType(), «payloadName»);
                }
            }
        '''
        return new ContainerLookup(result, containerName);
    }

    def ContainerLookup lookupObjectExpression(ObjectExpression exp) {
        switch (exp) {
            ObjectNavigationExpression:
                return lookup(exp)
            ObjectVariableReference:
                new ContainerLookup("", "var_" + exp.variableName + ".value")
            ImmutableAwareObjectExpression: {
                val expressionLookup = exp.expression.lookupObjectExpression
                val uuid = newUuid
                return new ContainerLookup(
                '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container c_«uuid» = create«IF exp.isImmutable»Immutable«ELSE»Mutable«ENDIF»Container(«expressionLookup.asContainerSupplier»);''', '''c_«uuid»''')
            }
            TypeReference: {
                var staticContainerName = "container_" + newUuid()
                return new ContainerLookup('''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container «staticContainerName» = super.getStaticDataContainer("«exp.typeName.namespace»", "«exp.typeName.name»");''',
                    staticContainerName);
            }
            default:
                return new ContainerLookup("", exp.expressionText)
        }
    }

    def dispatch String generateStatement(AssignStatement assignment) {
        if (assignment.reference instanceof ScriptExpressionReference) {
            val expression = (assignment.reference as ScriptExpressionReference).expression;
            if (expression instanceof AttributeSelector) {
                val attributeName = expression.attributeName
                val containerLookup = expression.objectExpression.lookupObjectExpression

                var String valueText = assignment.value.expressionText.wrapMeasured(assignment.unitDividend, assignment.unitDivisor, false)
                if (assignment.unitDividend !== null) {
                    if (assignment.integerType) {
                       valueText = '''«valueText» != null ? «valueText».toBigInteger() : «valueText»''';
                   } else {
                       valueText = '''super.getScale(«containerLookup.name».clazz, "«attributeName»").map(__scale -> «valueText» != null ? «valueText».setScale(__scale, java.math.RoundingMode.DOWN) : null).orElse(«valueText»)'''
                   }
                }
                return '''
                    «containerLookup.lookup»
                    super.updateAttribute(«containerLookup.name», "«attributeName»", «valueText»);
                '''
            } else if (expression instanceof ReferenceSelector) {
                val refLookup = assignment.reference.addRemoveReferenceText
                var valueText = asIdCollection(assignment.value)
                    return '''
                        /* Set reference */
                        if (isMapped(«refLookup.container.name».clazz) && isMappedReference(«refLookup.container.name».clazz, «refLookup.ref».getName())) {
                            «refLookup.container.lookup»
                            dao.setReference(«refLookup.ref», «refLookup.container.name».getId(), «valueText»);
                            write();
                        } else {
                            «refLookup.container.name».containerPayloadPut(«refLookup.ref».getName(), «assignment.value.asPayload()»);
                        }
                    '''
            }
        }
        val variableName = assignment.reference.referenceText
        // for measured values, always store in base units
        '''«variableName» = «assignment.value.expressionText»;'''

    }

    def dispatch String generateStatement(AddStatement statement) {
        if (statement.reference instanceof ScriptExpressionReference) {
            var ref = statement.reference as ScriptExpressionReference
            if (ref.expression instanceof CollectionVariableReference) {
                val varName = "var_" + (ref.expression as CollectionVariableReference).variableName + ".value";
                return '''«varName».add(«statement.value.expressionText»);'''
            }
        }
        val refText = statement.reference.addRemoveReferenceText
        val valueText = asIdCollection(statement.value)
        val uuid = newUuid()
        return '''
            /* Add existing container(s) to reference. */
            «refText.container.lookup»
            if (isMapped(«refText.container.name».clazz) && isMappedReference(«refText.container.name».clazz, «refText.ref».getName())) {
                dao.addReferences(«refText.ref», «refText.container.name».getId(), «valueText»);
                write();
            } else {
                    java.lang.String refName_«uuid» = «refText.ref».getName();
                    «refText.container.name».payload.putIfAbsent(refName_«uuid», new java.util.LinkedHashSet<hu.blackbelt.judo.dao.api.Payload>());
                    java.lang.Object payload_«uuid» = «asPayload(statement.value)»;
                    if (payload_«uuid» instanceof java.util.Collection) {
                        ((java.util.Collection)«refText.container.name».payload.get(refName_«uuid»)).addAll((java.util.Collection)payload_«uuid»);
                    } else {
                        ((java.util.Collection)«refText.container.name».payload.get(refName_«uuid»)).add(payload_«uuid»);
                    }
            }
        '''
    }

    def dispatch String generateStatement(RemoveStatement statement) {
        if (statement.reference instanceof ScriptExpressionReference) {
            var ref = statement.reference as ScriptExpressionReference
            if (ref.expression instanceof CollectionVariableReference) {
                val varName = "var_" + (ref.expression as CollectionVariableReference).variableName + ".value";
                return '''«varName».remove(«statement.value.expressionText»);'''
            }
        }
        val refText = statement.reference.addRemoveReferenceText
        val valueText = asIdCollection(statement.value)
        val uuid = newUuid()
        '''
            /* Remove existing container(s) from reference. */
            «refText.container.lookup»
            if (isMapped(«refText.container.name».clazz) && isMappedReference(«refText.container.name».clazz, «refText.ref».getName())) {
                dao.removeReferences(«refText.ref», «refText.container.name».getId(), «valueText»);
                write();
            } else {
                java.lang.Object payload_«uuid» = «asPayload(statement.value)»;
                log.trace("Removing payload: " + payload_«uuid»);
                java.lang.String refName_«uuid» = «refText.ref».getName();
                if (payload_«uuid» instanceof java.util.Collection) {
                    ((java.util.Collection)«refText.container.name».payload.get(refName_«uuid»)).removeAll((java.util.Collection)payload_«uuid»);
                } else {
                    ((java.util.Collection)«refText.container.name».payload.get(refName_«uuid»)).remove(payload_«uuid»);
                }
            }

        '''
    }

    def dispatch String generateStatement(ScriptUnsetStatement unsetStatement) {
        val reference = unsetStatement.reference as ScriptExpressionReference
        val refText = reference.addRemoveReferenceText
        '''
            «refText.container.lookup»
            «IF reference.expression instanceof DataExpression»
                if (isMapped(«refText.container.name».clazz) && isMappedAttribute(«refText.container.name».clazz, «refText.ref».getName())) {
                    super.updateAttribute(«refText.container.name», «refText.ref».getName(), null);
                    write();
                } else {
                    «refText.container.name».containerPayloadRemove(«refText.ref».getName());
                }
            «ELSE»
                if (isMapped(«refText.container.name».clazz) && isMappedReference(«refText.container.name».clazz, «refText.ref».getName())) {
                    «IF reference.expression instanceof ObjectExpression»
                    dao.unsetReference(«refText.ref», «refText.container.name».getId());
                    «ELSE»
                    dao.setReference(«refText.ref», «refText.container.name».getId(), java.util.Collections.emptyList());
                    «ENDIF»
                    write();
                } else {
                    «refText.container.name».containerPayloadRemove(«refText.ref».getName());
                }
            «ENDIF»
        '''
    }

    def String asIdCollection(ScriptExpressionReference assignable) {
        val expressionText = assignable.expressionText;
        if (assignable.expression instanceof CollectionExpression) {
            return '''«expressionText».stream().filter(java.util.Objects::nonNull).map(c -> c.getId()).collect(java.util.stream.Collectors.toCollection(java.util.LinkedHashSet::new))'''
        } else {
            return '''
            ((java.util.function.Supplier<java.util.Collection<java.util.UUID>>) () -> {
                hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container container = «expressionText»;
                if (container == null) {
                    return java.util.Collections.emptyList();
                } else {
                    return java.util.Collections.singleton(container.getId());
                }
            }).get()
            '''
        }
    }

    def dispatch String generateStatement(ScriptReturnStatement statement) {
        val uuid = newUuid
        '''
            «IF statement.value !== null»
                java.lang.Object p_«uuid» = «statement.value.asPayload()»;
                if (p_«uuid» != null) {
                    outputHolder.value = hu.blackbelt.judo.dao.api.Payload.map(this.outputName, p_«uuid»);
                }
            «ENDIF»
            return;
        '''
    }

    def dispatch String generateStatement(ScriptDeleteStatement statement) {
        val uuid = newUuid()
        if (statement.reference.expression instanceof CollectionExpression) {
            return '''
                for (hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container c : «statement.reference.expressionText») {
                    super.deleteElement(c);
                }
            ''';
        } else {
            return '''
                hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container c_«uuid» = «statement.reference.expressionText»;
                super.deleteElement(c_«uuid»);
            '''
        }
    }

    def dispatch String generateStatement(ScriptDeclaration declaration) {
        generateDeclaration(declaration.variable)
    }

    def dispatch String generateStatement(NewStatement statement) {
        '''«newStatementText(statement)»;'''
    }

    def dispatch String generateStatement(ScriptBlock block) {
        '''{
            «FOR statement : block.statements»
                «statement.generateLog»
                «statement.generateStatement»
            «ENDFOR»
            }
        '''
    }

    def dispatch String generateDeclaration(Variable variable) {
        generationError(variable)
    }

    def dispatch String generateDeclaration(IntegerVariable variable) {
        '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<java.math.BigInteger> var_«variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();'''
    }

    def dispatch String generateDeclaration(CustomVariable variable) {
        '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<java.lang.String> var_«variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();'''
    }

    def dispatch String generateDeclaration(DecimalVariable variable) {
        '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<java.math.BigDecimal> var_«variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();'''
    }

    def dispatch String generateDeclaration(BooleanVariable variable) {
        '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<java.lang.Boolean> var_«variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();'''
    }

    def dispatch String generateDeclaration(StringVariable variable) {
        '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<java.lang.String> var_«variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();'''
    }

    def dispatch String generateDeclaration(ObjectVariable variable) {
        '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container> var_«variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();'''
    }

    def dispatch String generateDeclaration(CollectionVariable variable) {
        '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<java.util.Collection<hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Container>> var_«variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();'''
    }

    def dispatch String generateDeclaration(TimestampVariable variable) {
        '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<java.time.OffsetDateTime> var_«variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();'''
    }

    def dispatch String generateDeclaration(TimeVariable variable) {
        '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<java.time.LocalTime> var_«variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();'''
    }

    def dispatch String generateDeclaration(DateVariable variable) {
        '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<java.time.LocalDate> var_«variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();'''
    }

    def dispatch String generateDeclaration(EnumerationVariable variable) {
        '''hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<java.lang.Integer> var_«variable.name» = new hu.blackbelt.judo.operation.utils.AbstractGeneratedScript.Holder<>();'''
    }

}

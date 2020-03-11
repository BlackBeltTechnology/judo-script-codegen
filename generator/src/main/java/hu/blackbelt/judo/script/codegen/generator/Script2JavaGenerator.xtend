package hu.blackbelt.judo.script.codegen.generator

import hu.blackbelt.judo.meta.expression.AttributeSelector
import hu.blackbelt.judo.meta.expression.Expression
import hu.blackbelt.judo.meta.expression.IntegerExpression
import hu.blackbelt.judo.meta.expression.ObjectExpression
import hu.blackbelt.judo.meta.expression.ReferenceSelector
import hu.blackbelt.judo.meta.expression.StringExpression
import hu.blackbelt.judo.meta.expression.TypeName
import hu.blackbelt.judo.meta.expression.VariableReference
import hu.blackbelt.judo.meta.expression.collection.CollectionNavigationFromObjectExpression
import hu.blackbelt.judo.meta.expression.collection.CollectionVariableReference
import hu.blackbelt.judo.meta.expression.constant.IntegerConstant
import hu.blackbelt.judo.meta.expression.constant.StringConstant
import hu.blackbelt.judo.meta.expression.numeric.IntegerArithmeticExpression
import hu.blackbelt.judo.meta.expression.numeric.IntegerOppositeExpression
import hu.blackbelt.judo.meta.expression.numeric.IntegerVariableReference
import hu.blackbelt.judo.meta.expression.numeric.Length
import hu.blackbelt.judo.meta.expression.object.ObjectNavigationExpression
import hu.blackbelt.judo.meta.expression.object.ObjectVariableReference
import hu.blackbelt.judo.meta.expression.string.Concatenate
import hu.blackbelt.judo.meta.expression.string.StringAttribute
import hu.blackbelt.judo.meta.expression.string.StringVariableReference
import hu.blackbelt.judo.meta.expression.variable.CollectionVariable
import hu.blackbelt.judo.meta.expression.variable.IntegerVariable
import hu.blackbelt.judo.meta.expression.variable.ObjectVariable
import hu.blackbelt.judo.meta.expression.variable.StringVariable
import hu.blackbelt.judo.meta.expression.variable.Variable
import hu.blackbelt.judo.meta.script.AddStatement
import hu.blackbelt.judo.meta.script.AssignStatement
import hu.blackbelt.judo.meta.script.Assignable
import hu.blackbelt.judo.meta.script.NewCollection
import hu.blackbelt.judo.meta.script.NewStatement
import hu.blackbelt.judo.meta.script.NewStatementParameter
import hu.blackbelt.judo.meta.script.RemoveStatement
import hu.blackbelt.judo.meta.script.Script
import hu.blackbelt.judo.meta.script.ScriptBlock
import hu.blackbelt.judo.meta.script.ScriptDeclaration
import hu.blackbelt.judo.meta.script.ScriptDeleteStatement
import hu.blackbelt.judo.meta.script.ScriptExpressionReference
import hu.blackbelt.judo.meta.script.ScriptForStatement
import hu.blackbelt.judo.meta.script.ScriptReference
import hu.blackbelt.judo.meta.script.ScriptReturnStatement
import hu.blackbelt.judo.meta.script.ScriptStatement
import hu.blackbelt.judo.meta.script.ScriptUnsetStatement
import hu.blackbelt.judo.meta.script.ScriptVariableReference
import hu.blackbelt.judo.meta.script.binding.OperationBinding
import java.util.UUID
import org.slf4j.LoggerFactory
import hu.blackbelt.judo.meta.expression.variable.CustomVariable
import hu.blackbelt.judo.meta.expression.variable.DecimalVariable
import hu.blackbelt.judo.meta.expression.variable.BooleanVariable
import hu.blackbelt.judo.meta.expression.NumericExpression
import hu.blackbelt.judo.meta.expression.constant.DecimalConstant
import hu.blackbelt.judo.meta.expression.numeric.DecimalOppositeExpression
import hu.blackbelt.judo.meta.expression.numeric.DecimalArithmeticExpression
import hu.blackbelt.judo.meta.script.ScriptIfStatement
import hu.blackbelt.judo.meta.expression.LogicalExpression
import hu.blackbelt.judo.meta.expression.numeric.DecimalVariableReference
import hu.blackbelt.judo.meta.expression.constant.BooleanConstant
import hu.blackbelt.judo.meta.expression.logical.IntegerComparison
import hu.blackbelt.judo.meta.expression.logical.DecimalComparison
import hu.blackbelt.judo.meta.expression.logical.BooleanVariableReference
import hu.blackbelt.judo.meta.expression.logical.StringComparison
import hu.blackbelt.judo.meta.expression.string.UpperCase
import hu.blackbelt.judo.meta.expression.string.LowerCase
import hu.blackbelt.judo.meta.expression.numeric.DecimalSwitchExpression
import hu.blackbelt.judo.meta.expression.variable.TimestampVariable
import hu.blackbelt.judo.meta.expression.TimestampExpression
import hu.blackbelt.judo.meta.expression.constant.TimestampConstant
import hu.blackbelt.judo.meta.expression.DateExpression
import hu.blackbelt.judo.meta.expression.constant.DateConstant
import hu.blackbelt.judo.meta.expression.variable.DateVariable
import hu.blackbelt.judo.meta.expression.numeric.IntegerAttribute
import hu.blackbelt.judo.meta.expression.numeric.DecimalAttribute
import hu.blackbelt.judo.meta.script.ScriptWhileStatement
import hu.blackbelt.judo.meta.expression.logical.KleeneExpression
import hu.blackbelt.judo.meta.expression.collection.ImmutableCollection
import hu.blackbelt.judo.meta.expression.object.ObjectSelectorExpression
import hu.blackbelt.judo.meta.expression.collection.SortExpression
import hu.blackbelt.judo.meta.expression.numeric.RoundExpression
import hu.blackbelt.judo.meta.expression.CollectionExpression
import hu.blackbelt.judo.meta.script.CallStatement
import hu.blackbelt.judo.meta.script.operation.BoundOperationCall
import hu.blackbelt.judo.meta.script.operation.ScriptOperationCall
import hu.blackbelt.judo.meta.script.operation.TypedOperationCall
import hu.blackbelt.judo.meta.expression.logical.NegationExpression
import hu.blackbelt.judo.meta.expression.logical.UndefinedAttributeComparison
import hu.blackbelt.judo.meta.expression.logical.UndefinedNavigationComparison
import hu.blackbelt.judo.meta.script.operation.BoundCollectionOperationCall
import hu.blackbelt.judo.meta.script.operation.UnboundCollectionOperationCall
import hu.blackbelt.judo.meta.script.operation.BoundObjectOperationCall

class Script2JavaGenerator {

    val log = LoggerFactory.getLogger(Script2JavaGenerator)

    def generateClassName(String operationName) {
        operationName.substring(0, 1).toUpperCase + operationName.substring(1);
    }

    def generatePackageName(TypeName typeName) {
        (typeName.namespace.replaceAll("::", ".") + "." + typeName.name).toLowerCase
    }

    def String getFqName(String namespace, String name) {
        '''«namespace»::«name»'''
    }

    def String replaceSeparator(String fqName) {
        fqName.replaceAll("::", ".")
    }

    def generate(Script script, OperationBinding operationBinding) {
        val block = script.blocks.get(0)
        val result = new StringBuilder();
        result.append('''
            package «operationBinding.typeName.generatePackageName»;
            
            import hu.blackbelt.judo.dao.api.DAO;
            import hu.blackbelt.judo.dao.api.Payload;
            import hu.blackbelt.judo.dao.api.IdentifierProvider;
            import hu.blackbelt.judo.dispatcher.api.Dispatcher;
            import hu.blackbelt.judo.meta.asm.runtime.AsmModel;
            import hu.blackbelt.judo.meta.asm.runtime.AsmUtils;
            
            import java.math.BigInteger;
            import java.math.BigDecimal;
            import java.util.Collections;
            import java.util.Collection;
            import java.util.Date;
            import java.util.List;
            import java.util.HashSet;
            import java.util.HashMap;
            import java.util.Arrays;
            import java.util.ArrayList;
            import java.util.Objects;
            import java.util.Map;
            import java.util.Optional;
            import java.util.UUID;
            import java.time.OffsetDateTime;
            import java.util.stream.Collectors;
            
            import java.util.function.Function;
            import java.util.function.BiFunction;
            import java.util.function.Supplier;
            
            import org.eclipse.emf.ecore.EClass;
            import org.eclipse.emf.ecore.EReference;
            
            public class «operationBinding.operationName.generateClassName» implements Function<Payload, Payload> {
            
                private static class Holder<T> { T value; }
            
                private DAO dao;
                private Dispatcher dispatcher;
                private IdentifierProvider idProvider;
                private AsmModel asmModel;
                
                private AsmUtils asmUtils;
                
                private String outputName;
                private int outputLowerBound;
                private int outputUpperBound;
            
                public «operationBinding.operationName.generateClassName»() {}

                private static final org.slf4j.Logger log = org.slf4j.LoggerFactory.getLogger("hu.blackbelt.judo.script.generated."+«operationBinding.operationName.generateClassName».class.getName());            
                
                public void setDao(DAO dao) {
                  this.dao = dao;
                }
                
                public void setDispatcher(Dispatcher dispatcher) {
                    this.dispatcher = dispatcher;
                }
            
                public void setIdProvider(IdentifierProvider idProvider) {
                    this.idProvider = idProvider;
                }
            
                public void setAsmModel(AsmModel asmModel) {
                    this.asmModel = asmModel;
                    this.asmUtils = new AsmUtils(asmModel.getResourceSet());
                }
                
                private long lastWrite = System.currentTimeMillis();
                
                private void write() { 
                    lastWrite = System.currentTimeMillis();
                }
                
                private boolean isMappedAttribute(EClass clazz, String name) {
                    return clazz.getEAllAttributes().stream().filter(r -> Objects.equals(r.getName(), name))
                    .findAny()
                    .flatMap(asmUtils::getMappedAttribute)
                    .isPresent()
                    ;
                }
                
                private boolean isMappedReference(EClass clazz, String name) {
                    return clazz.getEAllReferences().stream().filter(r -> Objects.equals(r.getName(), name))
                    .findAny()
                    .flatMap(asmUtils::getMappedReference)
                    .isPresent();
                }
                
                private Map<UUID, Map<EClass, Container>> containers = new HashMap<>();
                
                private void deleteContainer(UUID id) {                    
                    containers.get(id).values().stream().forEach(Container::delete);
                    containers.remove(id);
                }
                
                private Container createContainer(EClass clazz, Payload payload) {
                    Container result;
                    if (payload == null) {
                        result = new Container();
                    } else {
                        if (payload.containsKey("__identifier")) {
                            UUID id = (UUID) payload.get("__identifier");
                            if (!containers.containsKey(id)) {
                                containers.put(id, new HashMap<>());
                            }
                            Map<EClass, Container> containerMap = containers.get(id);
                            if (containerMap.containsKey(clazz)) {
                                Container existingContainer = containerMap.get(clazz);
                                existingContainer.updatePayload(payload);
                                result = existingContainer;
                            } else {
                                result = new Container(clazz, payload);
                                containerMap.put(clazz, result);
                            }
                        } else {
                            result = new Container(clazz, payload);
                        }
                    }
                    return result;
                } 
                
                private class Container {
                    private final Payload payload;
                    private EClass clazz;
                    private UUID uuid;
                    private long lastRefresh;
                    private boolean deleted;
                    
                    public Container(EClass clazz, Payload payload) {
                        this.clazz = clazz;
                        this.payload = payload;
                        this.uuid = (UUID) payload.get(idProvider.getName());
                    }
                    public Container() {
                        payload = null;
                        clazz = null;
                        uuid = null; 
                    }
                    
                    public void delete() {
                        deleted = true;
                    }
                    
                    private void updatePayload(Payload newPayload) {
                            for (String key : newPayload.keySet()) {
                                payload.put(key, newPayload.get(key));
                            }
                            clazz.getEAllAttributes().stream()
                                .map(a -> a.getName())
                                .filter(n -> isMappedAttribute(clazz, n))
                                .forEach(n -> { if (!newPayload.containsKey(n)) { payload.remove(n); } });
                            clazz.getEAllReferences().stream()
                                .map(a -> a.getName())
                                .filter(n -> isMappedReference(clazz, n))
                                .forEach(n -> { if (!newPayload.containsKey(n)) { payload.remove(n); } });                                
                            log.debug(String.format("Payload %s merged as %s", newPayload, payload));
                    }
                    
                    private Container refresh() {
                        if (lastWrite >= lastRefresh) {
                            if (uuid != null) {
                                lastRefresh = System.currentTimeMillis();
                                Payload newPayload = (Payload) dao.getByIdentifier(clazz, uuid).orElse(Payload.empty());
                                updatePayload(newPayload);
                            } else {
                                
                            }
                        }
                        return this;
                    }
                    
                    private Payload getPayload() {
                        if (deleted) { return Payload.empty(); } 
                        else { return refresh().payload; }
                    }
                }
                
                @Override
                public Payload apply(Payload exchange) {
                    Holder<Payload> outputHolder = new Holder<>();
                    doApply(exchange, outputHolder);
                    «IF script.output !== null»
                        if (outputHolder.value == null) {
                            if (this.outputLowerBound != 0) {
                                throw new RuntimeException("Script output is not set (missing return statement).");
                            } else {
                                if (this.outputUpperBound == 1) {
                                    outputHolder.value = Payload.map(this.outputName, Payload.empty());
                                } else {
                                    outputHolder.value = Payload.map(this.outputName, new HashSet<Payload>());
                                }
                            }
                            
                        }
                        return outputHolder.value;
                    «ELSE»
                        return null;
                    «ENDIF»
                }
                
                private void doApply(Payload exchange, Holder<Payload> outputHolder) {
                    «FOR input : script.inputs»
                    «IF input.upperBound == 1»
                        Holder<Container> var_«input.name» = new Holder<>();
                        var_«input.name».value = createContainer(
                        asmUtils.getClassByFQName("«getFqName(input.typeName.namespace, input.typeName.name).replaceSeparator»").get(),
                        (Payload) exchange.get("«input.name»"));
                    «ELSE»
                        Holder<List<Container>> var_«input.name» = new Holder<>();
                        var_«input.name».value = new ArrayList<>();
                        for (Object o : (Collection) exchange.get("«input.name»")) {
                            Payload p = (Payload) o;
                            Container c = createContainer(
                            asmUtils.getClassByFQName("«getFqName(input.typeName.namespace, input.typeName.name).replaceSeparator»").get(),
                            p);
                            var_«input.name».value.add(c); 
                        }
                    «ENDIF»
                    «ENDFOR»
                    Holder<Container> var_this = new Holder<>();
                    var_this.value = new Container();
                    «IF script.thisInstance !== null»
                        if (exchange != null && exchange.get("__this") != null) {
                            var_this.value = createContainer(
                            asmUtils.getClassByFQName("«getFqName(script.thisInstance.typeName.namespace, script.thisInstance.typeName.name).replaceSeparator»").get(),
                            (Payload)exchange.get("__this"));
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
        '''log.debug("«statement.toString.replaceAll('"', '\\"').replaceAll('\n', ' ')»");'''+"\n"
    }

    def dispatch String referenceText(ScriptReference scriptReference) {
        scriptReference.toString
    }

    def dispatch String referenceText(ScriptExpressionReference scriptExpressionReference) {
        scriptExpressionReference.expression.expressionText
    }

    def dispatch String referenceText(ScriptVariableReference variableReference) {
        "var_" + variableReference.variable.toString + ".value"
    }

    def dispatch String asPayload(NewStatementParameter parameter, boolean embedded) {
        var assignableText = parameter.value.asPayload(parameter.embedded)
        '''
            "«parameter.name»", «assignableText»
        '''
    }

    def dispatch String asPayload(NewCollection statement, boolean embedded) {
        '''
            new HashSet<Payload>(
            «IF statement.elements.empty»
                
            «ELSE»
            Arrays.asList(
                «FOR element : statement.elements SEPARATOR ',' »
                    «element.asPayload(embedded)»
                «ENDFOR»
            )
            «ENDIF»
            )
        '''
    }

    def String newStatementText(NewStatement newStatement, boolean embedded) {
        if (!embedded) {
            val fqName = getFqName(newStatement.namespace, newStatement.name);
            val randomUuid = uuid()
            '''
                ((Supplier<Container>) () -> {        
                    EClass clazz_«randomUuid» = asmUtils.getClassByFQName("«fqName.replaceSeparator»").get();
                    if (asmUtils.isMappedTransferObjectType(clazz_«randomUuid»)) {
                        Payload payload_«randomUuid» = dao.create(clazz_«randomUuid»,
                        «IF newStatement.parameters.empty»
                            Payload.empty()
                        «ELSE»
                            Payload.map(
                            «FOR param : newStatement.parameters SEPARATOR ', '»
                                «param.asPayload(embedded)»
                            «ENDFOR»
                            )
                        «ENDIF»
                        );
                        «IF !newStatement.parameters.empty»
                            «FOR param : newStatement.parameters»
                                if (!isMappedAttribute(clazz_«randomUuid», "«param.name»")) {
                                    payload_«randomUuid».put(«param.asPayload(embedded)»);
                                }
                            «ENDFOR»
                        «ENDIF»
                        
                        write();
                        UUID uuid_«randomUuid» = (UUID) payload_«randomUuid».get(idProvider.getName());
                        return createContainer(clazz_«randomUuid», payload_«randomUuid»);
                    } else {
                        Payload payload_«randomUuid» = 
                        «IF newStatement.parameters.empty»
                            Payload.empty()
                        «ELSE»
                            Payload.map(
                            «FOR param : newStatement.parameters SEPARATOR ', '»
                                «param.asPayload(embedded)»
                            «ENDFOR»
                            )
                        «ENDIF»;
                        return createContainer(clazz_«randomUuid», payload_«randomUuid»);
                    }
                }).get()
            '''
        } else {
            '''
                «IF newStatement.parameters.empty»
                    Payload.empty()
                «ELSE»
                    Payload.map(
                    «FOR param : newStatement.parameters SEPARATOR ', '»
                        "«param.name»", «param.value.asPayload(embedded)»
                    «ENDFOR»
                    )
                «ENDIF»
            '''
        }
    }

    def uuid() {
        UUID.randomUUID.toString.replaceAll("-", "")
    }

    def dispatch String asPayload(NewStatement newStatement, boolean embedded) {
        var text = newStatement.newStatementText(embedded)
        '''
            «IF embedded»
                «text»
            «ELSE»
                «text».getPayload()
            «ENDIF»
        '''
    }

    def dispatch String assignableText(NewStatement newStatement) {
        return newStatementText(newStatement, false);
    }

    def dispatch String assignableText(NewCollection newCollection) {
        '''
            ((Supplier<List<Container>>) () -> { 
                List<Container> result = new ArrayList<>();
                «FOR elem : newCollection.elements»
                    result.add(«elem.assignableText»);
                «ENDFOR»
                return result;
            }).get()
        '''
    }

    def dispatch String assignableText(ImmutableCollection exp) {
        val classFqName = getFqName(exp.elementName.namespace, exp.elementName.name).replaceSeparator;
        val String uuid = uuid()
        val String payloadName = "payloads_" + uuid;
        val String clazzName = "clazz_" + uuid;
        '''
            ((Supplier<List<Container>>) () -> {
                List<Container> result = new ArrayList<>();
                EClass «clazzName» = asmUtils.getClassByFQName("«classFqName»").get();
                List<Payload> «payloadName» = dao.getAllOf(«clazzName»);
                for (Payload payload : «payloadName») { 
                    result.add(
                        createContainer(«clazzName», payload)
                );
            }
            return result;
            }).get()
        '''

    }

    def dispatch String assignableText(Assignable assignable) {
        generationError(assignable)
    }

    def dispatch String assignableText(Expression expression) {
        expression.expressionText
    }
    
    def dispatch String assignableText(ScriptOperationCall operationCall) {
        val operationFqName = String.format("%s::%s#%s", operationCall.namespace, operationCall.name, operationCall.operationName).replaceSeparator
        val operationCallParam = operationCall.input
        val uuid = uuid()
        val collection = operationCall instanceof BoundCollectionOperationCall || operationCall instanceof UnboundCollectionOperationCall
        val returnType = collection ? "List<Container>" : "Container"         
        '''
            ((Supplier<«returnType»>) () -> {
             Payload payload_«uuid» = Payload.empty();
            «IF operationCallParam !== null»                
                payload_«uuid».put("«operationCallParam.name»", «operationCallParam.value.asPayload(false)»);
            «ENDIF»
            «IF operationCall instanceof BoundOperationCall /* add this' id */»                
                payload_«uuid».put("__identifier", «operationCall.subject.asPayload(false)».get("__identifier"));
            «ENDIF»           
            Map<String, Object> callResult_«uuid» = dispatcher.callOperation("«operationFqName»", payload_«uuid»);
            write();           
            «returnType» container_«uuid»;
            «IF operationCall instanceof TypedOperationCall»
                Payload result_«uuid» = Payload.asPayload(callResult_«uuid»);
                «IF !collection»
                container_«uuid» = createContainer(
                asmUtils.getClassByFQName("«getFqName(operationCall.typeName.namespace, operationCall.typeName.name).replaceSeparator»").get(),
                (Payload) result_«uuid».get("«operationCall.outputName»"));
                «ELSE»
                    container_«uuid» = new ArrayList<>();
                    for (Object o_«uuid» : (Collection) result_«uuid».get("«operationCall.outputName»")) {
                        Payload p_«uuid» = (Payload)o_«uuid»;
                        Container c_«uuid» = createContainer(
                        asmUtils.getClassByFQName("«getFqName(operationCall.typeName.namespace, operationCall.typeName.name).replaceSeparator»").get(),
                        p_«uuid»);
                        container_«uuid».add(c_«uuid»);
                    }
                «ENDIF»
            «ELSE»
                container_«uuid» = «IF !collection»createContainer(null, null)«ELSE»new HashSet<>(Arrays.asList(createContainer(null, null)))«ENDIF»;
            «ENDIF»
            
            return container_«uuid»;
            }).get()
        '''

    }

    def dispatch String assignableText(ObjectSelectorExpression exp) {
        switch (exp.operator) {
            case HEAD: return '''«exp.collectionExpression.assignableText».get(0)'''
            default: return exp.collectionExpression.assignableText
        }

    }

    def dispatch String assignableText(SortExpression exp) {
        '''«exp.collectionExpression.assignableText».stream().sorted((c1, c2) -> c1.uuid.compareTo(c2.uuid)).collect(Collectors.toList())'''
    }

    def dispatch String assignableText(CollectionNavigationFromObjectExpression exp) {
        var from = exp.objectExpression.lookupObjectExpression
        val String randomUuid = UUID.randomUUID.toString.replaceAll("-", "");
        val String payloadName = "payloads_" + randomUuid;
        val String refName = "ref_" + randomUuid;
        '''
            ((Supplier<List<Container>>) () -> {
                List<Container> result = new ArrayList<>();
            EReference «refName» = «from.key».clazz.getEAllReferences().stream().filter(r -> Objects.equals(r.getName(), "«exp.referenceName»")).findAny().get();
            List<Payload> «payloadName» = dao.getNavigationResultAt(«from.key».uuid, ref_«randomUuid»);
            for (Payload payload : «payloadName») { 
                result.add(
                    createContainer(«refName».getEReferenceType(), payload)
                );
            }
            return result;
                
            }).get()
        '''
    }
    
    def dispatch String assignableText(ObjectNavigationExpression exp) {
        var from = exp.lookupObjectExpression
        return '''
            ((Supplier<Container>) () -> {
                «from.value»
                return «from.key»;
            }).get()
        '''
    }
    

    def dispatch String assignableText(ScriptExpressionReference reference) {
        reference.expression.assignableText
    }

    def dispatch String assignableText(ScriptVariableReference reference) {
        reference.variable.expressionText
    }

    def dispatch String expressionText(Expression expression) {
        generationError(expression)
    }

    def dispatch String expressionText(VariableReference variableReference) {
        generationError(variableReference)
    }

    def dispatch String expressionText(ObjectVariableReference expression) {
        return "var_" + expression.variableName + ".value"
    }

    def dispatch String expressionText(CollectionVariableReference expression) {
        return "var_" + expression.variableName + ".value"
    }

    def dispatch String asPayload(Expression expression, boolean embedded) {
        expression.expressionText
    }

    def dispatch String asPayload(ObjectVariableReference reference, boolean embedded) {
            '''var_«reference.variable.name».value.getPayload()'''
    }
    
    def dispatch String asPayload(CollectionVariableReference reference, boolean embedded) {
        '''
            var_«reference.variable.name».value.stream().map(
                    container ->
            container.getPayload()
            ).collect(Collectors.toSet())
        '''
    }

    def dispatch asPayload(ObjectSelectorExpression exp, boolean embedded) {
        return exp.assignableText + ".getPayload()"
    }

    def dispatch String asPayload(ScriptExpressionReference scriptExpression, boolean embedded) {
        scriptExpression.expression.asPayload(embedded)
    }

    def dispatch String asPayload(ObjectNavigationExpression objectNavigation, boolean embedded) {
        val lookup = lookup(objectNavigation);
        '''
            ((Supplier<Container>) () -> {
                «lookup.value»
                return «lookup.key»;
            }).get().getPayload()
        '''
    }
    
    def dispatch String asPayload(CollectionNavigationFromObjectExpression collectionNavigation, boolean embedded) {
        val containerList = collectionNavigation.assignableText
        '''
                «containerList».stream().map(container -> container.getPayload()).collect(Collectors.toSet())                
        '''
    }
    
    def dispatch String asPayload(ScriptOperationCall operationCall, boolean embedded) {
        if (operationCall instanceof BoundCollectionOperationCall || operationCall instanceof UnboundCollectionOperationCall) {
            '''«operationCall.assignableText».stream().map(container -> container.getPayload()).collect(Collectors.toSet())'''
        } else {
            '''«operationCall.assignableText».getPayload()'''
        }
    }

    def dispatch String expressionText(ScriptExpressionReference exp) {
        return exp.expression.expressionText
    }

    def dispatch String expressionText(TimestampExpression exp) {
        switch (exp) {
            TimestampConstant: '''OffsetDateTime.parse("«exp.value»")"'''
            default:
                generationError(exp)
        }
    }

    def dispatch String expressionText(DateExpression exp) {
        switch (exp) {
            DateConstant: '''new Date(«exp.value.time»)'''
            default:
                generationError(exp)
        }
    }
    
    def String wrapUndefined(CharSequence operation, String left, String right, String type, String leftType, String rightType) {
        val uuid = uuid()
        '''
        ((BiFunction<«leftType», «rightType», «type»>) (left_«uuid», right_«uuid») -> {
            return ((Objects.isNull(left_«uuid») || Objects.isNull(right_«uuid»)) ? null : («operation.toString().replaceAll("left", "left_"+uuid).replaceAll("right", "right_"+uuid)»)); 
        }).apply((«leftType»)«left», («rightType»)«right»)
        '''
    }
    
        def String wrapUndefined(CharSequence operation, String left, String type, String leftType) {
        val uuid = uuid()
        '''
        ((Function<«leftType», «type»>) (left_«uuid») -> {
            return ((Objects.isNull(left_«uuid») ? null : («operation.toString().replaceAll("left", "left_"+uuid)»))); 
        }).apply((«leftType»)«left»)
        '''
    }
    
    
    def dispatch String expressionText(LogicalExpression exp) {
        switch (exp) {
            BooleanConstant: '''Boolean.valueOf(«exp.isValue»)'''
            IntegerComparison: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText                                                               
                switch (exp.operator) {
                    case EQUAL: '''left.compareTo(right) == 0'''.wrapUndefined(left, right, "Boolean", "BigInteger", "BigInteger")
                    case GREATER_OR_EQUAL: '''left.compareTo(right) >= 0'''.wrapUndefined(left, right, "Boolean", "BigInteger", "BigInteger")
                    case GREATER_THAN: '''left.compareTo(right) > 0'''.wrapUndefined(left, right, "Boolean", "BigInteger", "BigInteger")
                    case LESS_OR_EQUAL: '''left.compareTo(right) <= 0'''.wrapUndefined(left, right, "Boolean", "BigInteger", "BigInteger")
                    case LESS_THAN: '''left.compareTo(right) < 0'''.wrapUndefined(left, right, "Boolean", "BigInteger", "BigInteger")
                    case NOT_EQUAL: '''left.compareTo(right) != 0'''.wrapUndefined(left, right, "Boolean", "BigInteger", "BigInteger")
                }
            }
            DecimalComparison: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case EQUAL: '''left.compareTo(new BigDecimal(String.valueOf(right))) == 0'''.wrapUndefined(left, right, "Boolean", "Comparable", "Object")
                    case GREATER_OR_EQUAL: '''left.compareTo(new BigDecimal(String.valueOf(right))) >= 0'''.wrapUndefined(left, right, "Boolean", "Comparable", "Object")
                    case GREATER_THAN: '''left.compareTo(new BigDecimal(String.valueOf(right))) > 0'''.wrapUndefined(left, right, "Boolean", "Comparable", "Object")
                    case LESS_OR_EQUAL: '''left.compareTo(new BigDecimal(String.valueOf(right))) <= 0'''.wrapUndefined(left, right, "Boolean", "Comparable", "Object")
                    case LESS_THAN: '''left.compareTo(new BigDecimal(String.valueOf(right))) < 0'''.wrapUndefined(left, right, "Boolean", "Comparable", "Object")
                    case NOT_EQUAL: '''left.compareTo(new BigDecimal(String.valueOf(right))) != 0'''.wrapUndefined(left, right, "Boolean", "Comparable", "Object")
                }
            }
            BooleanVariableReference: {
                "var_" + exp.variableName + ".value"
            }
            StringComparison: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case EQUAL: '''(left.equals(right))'''.wrapUndefined(left, right, "Boolean", "String", "Object")
                    case NOT_EQUAL: '''(!left.equals(right))'''.wrapUndefined(left, right, "Boolean", "String", "Object")
                    case GREATER_OR_EQUAL: '''(left.compareTo(right) >= 0)'''.wrapUndefined(left, right, "Boolean", "String", "Object")
                    case GREATER_THAN: '''(left».compareTo(right) > 0)'''.wrapUndefined(left, right, "Boolean", "String", "Object")
                    case LESS_OR_EQUAL: '''(left».compareTo(right) <= 0)'''.wrapUndefined(left, right, "Boolean", "String", "Object")
                    case LESS_THAN: '''(left.compareTo(right) < 0)'''.wrapUndefined(left, right, "Boolean", "String", "Object")
                }
            }
            KleeneExpression: {
                val left = exp.left.expressionText
                val right = exp.right.expressionText
                switch (exp.operator) {
                    case AND: '''(«left» && «right»)'''.wrapUndefined(left, right, "Boolean", "Boolean", "Boolean")
                    case OR: '''(«left» || «right»)'''.wrapUndefined(left, right, "Boolean", "Boolean", "Boolean")
                    case IMPLIES: '''(!«left» || «right»)'''.wrapUndefined(left, right, "Boolean", "Boolean", "Boolean")
                    case XOR: '''(«left» && !«right») || (!«left» && «right»)'''.wrapUndefined(left, right, "Boolean", "Boolean", "Boolean")
                }
            }
            NegationExpression: {
                '''(!(left))'''.wrapUndefined(exp.expression.expressionText, "Boolean", "Boolean")
            }
            UndefinedAttributeComparison: {
                '''Objects.isNull(«exp.attributeSelector.objectExpression.lookupObjectExpression.key».getPayload().get("«exp.attributeSelector.attributeName»"))'''
            }
            UndefinedNavigationComparison: {
                val lookup = exp.objectNavigationExpression.lookupObjectExpression
                '''
                ((Supplier<Boolean>) () -> {
                    «lookup.value»
                    return Objects.isNull(«lookup.key»);
                }).get()
                '''
            }
            
            default:
                generationError(exp)
        }
    }

    def dispatch String expressionText(NumericExpression exp) {
        switch (exp) {
            DecimalArithmeticExpression: {
                var operandText = switch (exp.operator) {
                    case ADD: 'add'
                    case SUBSTRACT: 'subtract'
                    case MULTIPLY: 'multiply'
                    case DIVIDE: 'divide'
                }
                '''new BigDecimal(String.valueOf(left)).«operandText»(new BigDecimal(String.valueOf(right)))'''.wrapUndefined(exp.left.expressionText, exp.right.expressionText, "BigDecimal", "Object", "Object")
            }
            DecimalConstant: '''BigDecimal.valueOf(«exp.value.toString»)'''
            DecimalOppositeExpression: '''left.negate()'''.wrapUndefined(exp.expression.expressionText, "BigDecimal", "BigDecimal")
            DecimalVariableReference: '''var_«exp.variableName».value'''
            DecimalSwitchExpression: '''(
                «FOR switchCase : exp.cases SEPARATOR ':'»
                    («switchCase.condition.expressionText») ? 
                        new BigDecimal(String.valueOf(«switchCase.expression.expressionText»))
                «ENDFOR»
                : («exp.defaultExpression.expressionText»)
                )
            '''
            DecimalAttribute: '''(new BigDecimal(left.toString()))'''.wrapUndefined('''«exp.objectExpression.lookupObjectExpression.key».getPayload().get("«exp.attributeName»")''', "BigDecimal", "Object")
            default:
                generationError(exp)
        }
    }

    def dispatch String expressionText(IntegerExpression exp) {
        switch (exp) {
            IntegerArithmeticExpression: {
                var operandText = switch (exp.operator) {
                    case ADD: 'add'
                    case SUBSTRACT: 'subtract'
                    case MODULO: 'mod'
                    case MULTIPLY: 'multiply'
                    case DIVIDE: 'divide'
                }
                '''left.«operandText»(right)'''.wrapUndefined(exp.left.expressionText, exp.right.expressionText, "BigInteger", "BigInteger", "BigInteger")
            }
            IntegerConstant: '''BigInteger.valueOf(«exp.value.toString»)'''
            IntegerOppositeExpression: '''left.negate()'''.wrapUndefined(exp.expression.expressionText, "BigInteger", "BigInteger")
            Length: '''BigInteger.valueOf(left.length())'''.wrapUndefined(exp.expression.expressionText, "BigInteger", "String")
            IntegerVariableReference:
                "var_" + exp.variable.name + ".value"
            IntegerAttribute: '''(new BigInteger(left.toString()))'''.wrapUndefined('''«exp.objectExpression.lookupObjectExpression.key».getPayload().get("«exp.attributeName»")''', "BigInteger", "Object")
            RoundExpression: '''(left).setScale(0, java.math.RoundingMode.HALF_UP).toBigInteger()'''.wrapUndefined(exp.expression.expressionText, "BigInteger", "BigDecimal")
            default:
                generationError(exp)
        }
    }

    def dispatch String expressionText(StringExpression expression) {
        switch (expression) {
            StringConstant: '''"«expression.value»"'''
            StringVariableReference: '''var_«expression.variable.name».value'''
            Concatenate: '''(left + right)'''.wrapUndefined(expression.left.expressionText, expression.right.expressionText, "String", "String", "String")
            UpperCase: '''left.toUpperCase()'''.wrapUndefined(expression.expression.expressionText, "String", "String")
            LowerCase: '''left.toLowerCase()'''.wrapUndefined(expression.expression.expressionText, "String", "String")
            StringAttribute: '''((String)«expression.objectExpression.lookupObjectExpression.key».getPayload().get("«expression.attributeName»"))'''
            default:
                generationError(expression)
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
        '''«operationCall.assignableText»;'''
    }

    def dispatch String generateStatement(ScriptIfStatement statement) {
        val singleThen = !(statement.ifBranch instanceof ScriptBlock)
        val singleElse = !(statement.elseBranch instanceof ScriptBlock) 
        '''
            if (Boolean.TRUE.equals(«statement.condition.expressionText»)) 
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
            for (Container var_«statement.variable.name»_value : «statement.references.assignableText») {
                Holder<Container> var_«statement.variable.name» = new Holder<>();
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

    def Pair<String, Pair<String, String>> addRemoveReferenceText(ScriptReference ref) {
        var Pair<String, String> base;
        var String referenceName
        switch (ref) {
            ScriptExpressionReference: {
                val exp = ref.expression;
                switch (exp) {
                    CollectionNavigationFromObjectExpression: {
                        referenceName = exp.referenceName
                        base = lookupObjectExpression(exp.objectExpression)
                    }
                    ObjectNavigationExpression: {
                        referenceName = exp.referenceName
                        base = lookupObjectExpression(exp.objectExpression)
                    }
                    default:
                        generationError(exp)
                }
            }
        }
        return base.key -> (
            base.value ->
            '''«base.key».clazz.getEAllReferences().stream().filter(r -> Objects.equals(r.getName(), "«referenceName»")).findAny().get()''');

    }

    def Pair<String, String> lookup(ObjectNavigationExpression exp) {
        var Pair<String, String> s;
        var String result = "";
        if (exp.objectExpression instanceof ObjectNavigationExpression) {
            s = lookup(exp.objectExpression as ObjectNavigationExpression)
            result += s.value;
        } else {
            var containerName = exp.objectExpression.variableName;
            s = "var_" + containerName + ".value" -> "";
        }
        val String randomUuid = uuid();
        var String containerName = "container_" + randomUuid
        val String payloadName = "payload_" + randomUuid;
        val String refName = "ref_" + randomUuid;
        result = '''
            «s.value»
            Container «containerName»;
            EReference «refName» = «s.key».clazz.getEAllReferences().stream().filter(r -> Objects.equals(r.getName(), "«exp.referenceName»")).findAny().get();            
            if (asmUtils.isMappedTransferObjectType(«s.key».clazz)) {
                List<Payload> «payloadName»s = dao.getNavigationResultAt(«s.key».uuid, ref_«randomUuid»);
                if («payloadName»s.isEmpty()) {
                    «containerName» = null;
                } else {
                    Payload «payloadName» = «payloadName»s.get(0); 
                    «containerName» = createContainer(«refName».getEReferenceType(), «payloadName»);
                }
            } else {
                Payload «payloadName» = (Payload)«s.key».getPayload().get("«exp.referenceName»");
                «containerName» = createContainer(«refName».getEReferenceType(), «payloadName»);
            }
        '''
        return containerName -> result;
    }

    def lookupObjectExpression(ObjectExpression exp) {
        if (exp instanceof ObjectNavigationExpression) {
            return lookup(exp)
        }
        if (exp instanceof ObjectVariableReference) {
            return "var_" + exp.variableName + ".value" -> ""
        }
    }

    def dispatch String generateStatement(AssignStatement assignment) {
        if (assignment.reference instanceof ScriptExpressionReference) {
            val expression = (assignment.reference as ScriptExpressionReference).expression;
            if (expression instanceof AttributeSelector) {
                val attributeName = expression.attributeName
                val baseString = expression.objectExpression.lookupObjectExpression
                val base = baseString.key
                val randomUuid = UUID.randomUUID.toString.replaceAll("-", "")
                val lookupString = '''
                    Payload instance_«randomUuid»;
                    if (asmUtils.isMappedTransferObjectType(«base».clazz)) {
                        instance_«randomUuid» = (Payload) dao.getByIdentifier(«base».clazz, «base».uuid).get();
                    } else {
                        instance_«randomUuid» = «base».getPayload();
                    }
                '''
                val updateString = '''
                    instance_«randomUuid».put("«attributeName»", «assignment.value.assignableText»);
                    if (asmUtils.isMappedTransferObjectType(«base».clazz)) {
                        if (isMappedAttribute(«base».clazz, "«attributeName»")) {
                            «base».updatePayload(dao.update(«base».clazz, instance_«randomUuid»));
                        write();
                        } else {
                            «base».updatePayload(instance_«randomUuid»);
                        }
                    }
                '''
                return '''
                    «baseString.value»
                    «lookupString»
                    «updateString»
                '''
            } else if (expression instanceof ReferenceSelector) {
                val refText = assignment.reference.addRemoveReferenceText
                if (assignment.value instanceof NewStatement || assignment.value instanceof NewCollection) {
                    val payload = asPayload(assignment.value, true);
                    if (assignment.value instanceof NewStatement) {
                        val uuid = uuid()
                        return '''
                            «refText.value.key»
                            if (asmUtils.isMappedTransferObjectType(«refText.key».clazz)) {
                                dao.createNavigationInstanceAt(«refText.key».uuid, «refText.value.value», «payload»);
                                write();
                            } else {
                                String refName_«uuid» = «refText.value.value».getName();
                                «refText.key».getPayload().put(refName_«uuid», «payload»);
                            }
                        '''
                    } else {
                        val uuid = uuid()
                        val loopVar = '''payload_«uuid»'''
                        return '''
                            if (asmUtils.isMappedTransferObjectType(«refText.key».clazz)) {
                                «refText.value.key»
                                for (Payload  «loopVar» : «payload») {
                                dao.createNavigationInstanceAt(«refText.key».uuid, «refText.value.value», «loopVar»);
                                    write();
                                }
                            } else {
                                for (Payload  «loopVar» : «payload») {
                                    «refText.key».getPayload().put(«refText.value.value».getName(), «payload»);
                                }
                            }
                        '''
                    }
                } else {
                    val valueText = asIdCollection(assignment.value)
                    return '''
                        if (asmUtils.isMappedTransferObjectType(«refText.key».clazz)) {
                            «refText.value.key»
                            dao.setReference(«refText.value.value», «refText.key».uuid, «valueText»);
                            write();
                        } else {
                            «refText.key».getPayload().put(«refText.value.value».getName(), «assignment.value.asPayload(false)»);
                        }
                    '''
                }
            }
        }
        val variableName = assignment.reference.referenceText
        '''«variableName» = «assignment.value.assignableText»;'''
    }

    def dispatch String generateStatement(AddStatement statement) {
        if (statement.reference instanceof ScriptExpressionReference) {
            var ref = statement.reference as ScriptExpressionReference
            if (ref.expression instanceof CollectionVariableReference) {
                val varName = "var_" + (ref.expression as CollectionVariableReference).variableName +
                    ".value";
                return '''«varName».add(«statement.value.assignableText»);'''
            }
        }
        val refText = statement.reference.addRemoveReferenceText
        if (statement.value instanceof NewStatement || statement.value instanceof NewCollection) {
            val payload = asPayload(statement.value, true)
            if (statement.value instanceof NewStatement) {
                val uuid = uuid()
                return '''
                    «refText.value.key»                
                    if (asmUtils.isMappedTransferObjectType(«refText.key».clazz)) {
                        «refText.key».updatePayload(dao.createNavigationInstanceAt(«refText.key».uuid, «refText.value.value», «payload»));
                        write();
                    } else {
                        String refName_«uuid» = «refText.value.value».getName();
                        if (!«refText.key».getPayload().containsKey(refName_«uuid»)) {
                            «refText.key».payload.put(refName_«uuid», new HashSet<Payload>());
                        }
                        ((Collection)«refText.key».payload.get(refName_«uuid»)).add(«payload»);
                    }
                '''
            } else {
                val loopVar = '''payload_«uuid()»'''
                return '''
                    «refText.value.key»
                    for (Payload  «loopVar» : «payload») {
                    «refText.key».updatePayload(dao.createNavigationInstanceAt(«refText.key».uuid, «refText.value.value», «loopVar»));
                        write();
                    }
                '''
            }
        } else {
            val valueText = asIdCollection(statement.value)
            val uuid = uuid()
            return '''
                if (asmUtils.isMappedTransferObjectType(«refText.key».clazz)) {
                    «refText.value.key»
                    dao.addReferences(«refText.value.value», «refText.key».uuid, «valueText»);
                    write();
                } else {
                        String refName_«uuid» = «refText.value.value».getName();
                        if (!«refText.key».getPayload().containsKey(refName_«uuid»)) {
                            «refText.key».payload.put(refName_«uuid», new HashSet<Payload>());
                        }
                        ((Collection)«refText.key».payload.get(refName_«uuid»)).add(«asPayload(statement.value, true)»);
                }
            '''
        }
    }

    def dispatch String generateStatement(RemoveStatement statement) {
        val refText = statement.reference.addRemoveReferenceText
        val valueText = asIdCollection(statement.value)
        val uuid = uuid()
        '''
            if (asmUtils.isMappedTransferObjectType(«refText.key».clazz)) {
            «refText.value.key»
            dao.removeReferences(«refText.value.value», «refText.key».uuid, «valueText»);
            write();
            } else {
                Payload payload_«uuid» = «asPayload(statement.value, true)»;
                log.trace("Removing payload: " + payload_«uuid»);
                String refName_«uuid» = «refText.value.value».getName();
                ((Collection)«refText.key».getPayload().get(refName_«uuid»)).remove(payload_«uuid»);
            }
        '''
    }

    def dispatch String generateStatement(ScriptUnsetStatement unsetStatement) {
        val refText = (unsetStatement.reference as ScriptExpressionReference).addRemoveReferenceText
        '''
            if (asmUtils.isMappedTransferObjectType(«refText.key».clazz)) {
            «refText.value.key»
            dao.unsetReference(«refText.value.value», «refText.key».uuid);
            write();
            } else {
                «refText.key».getPayload().remove(«refText.value.value».getName());
            }
        '''
    }

    def String asIdCollection(Assignable assignable) {
        val assignableText = assignable.assignableText;
        var collection = false
        if (assignable instanceof ScriptExpressionReference) {
            if (assignable.expression instanceof CollectionExpression) {
                collection = true;
            }
        }
        if (collection) {
            return '''«assignableText».stream().map(container -> container.getPayload().get("__identifier")).collect(Collectors.toSet())'''
        } else {
            return '''Collections.singleton(«assignableText».uuid)'''
        }
    }

    def dispatch String generateStatement(ScriptReturnStatement statement) {
        '''
            «IF statement.value !== null»
            outputHolder.value = Payload.map(this.outputName, «statement.value.asPayload(false)»);
            «ENDIF» 
            return; 
        '''
    }

    def dispatch String generateStatement(ScriptDeleteStatement statement) {
        val base = statement.reference.toString
        '''
            dao.delete(var_«base».value.clazz, var_«base».value.uuid);
            deleteContainer(var_«base».value.uuid);
            write();
        '''
    }

    def dispatch String generateStatement(ScriptDeclaration declaration) {
        generateDeclaration(declaration.variable)
    }

    def dispatch String generateStatement(NewStatement statement) {
        '''«newStatementText(statement, false)»;'''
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
        '''Holder<BigInteger> var_«variable.name» = new Holder<>();'''
    }

    def dispatch String generateDeclaration(CustomVariable variable) {
        '''Holder<String> var_«variable.name» = new Holder<>();'''
    }

    def dispatch String generateDeclaration(DecimalVariable variable) {
        '''Holder<BigDecimal> var_«variable.name» = new Holder<>();'''
    }

    def dispatch String generateDeclaration(BooleanVariable variable) {
        '''Holder<Boolean> var_«variable.name»= new Holder<>();'''
    }

    def dispatch String generateDeclaration(StringVariable variable) {
        '''Holder<String> var_«variable.name»= new Holder<>();'''
    }

    def dispatch String generateDeclaration(ObjectVariable variable) {
        '''Holder<Container> var_«variable.name»= new Holder<>();'''
    }

    def dispatch String generateDeclaration(CollectionVariable variable) {
        '''Holder<List<Container>> var_«variable.name»= new Holder<>();'''
    }

    def dispatch String generateDeclaration(TimestampVariable variable) {
        '''Holder<OffsetDateTime> var_«variable.name» = new Holder<>();'''
    }

    def dispatch String generateDeclaration(DateVariable variable) {
        '''Holder<Date> var_«variable.name»= new Holder<>();'''
    }

}
